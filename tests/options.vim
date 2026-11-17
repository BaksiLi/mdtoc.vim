set nocompatible
set encoding=utf-8
let s:root = fnamemodify(resolve(expand('<sfile>:p')), ':h:h')
execute 'set runtimepath^='.fnameescape(s:root)
runtime plugin/mdtoc.vim
call assert_false(exists('*mdtoc#generate'), 'settings do not eagerly load implementation')

function! s:ClearOptions() abort
  for l:name in ['auto_update_on_save', 'include_headings_before',
        \ 'list_item_char', 'list_indent_text', 'cycle_list_item_markers',
        \ 'dont_insert_fence', 'fence_text', 'fence_closing_text',
        \ 'fence_hidden_markdown_style']
    for l:prefix in ['vmt_', 'mdtoc_']
      execute 'unlet! g:'.l:prefix.l:name
    endfor
  endfor
endfunction

function! s:Reload() abort
  unlet! g:loaded_mdtoc
  runtime plugin/mdtoc.vim
endfunction

function! s:Buffer(lines) abort
  enew!
  setlocal modifiable filetype=markdown expandtab shiftwidth=4
  call setline(1, a:lines)
  call cursor(1, 1)
endfunction

function! s:Links() abort
  return filter(getline(1, '$'), 'v:val =~# ''^\s*[*+-] \[''')
endfunction

try
  for s:prefix in ['vmt_', 'mdtoc_']
    call s:ClearOptions()
    let g:{s:prefix.'list_item_char'} = '-'
    let g:{s:prefix.'list_indent_text'} = '  '
    let g:{s:prefix.'include_headings_before'} = 1
    let g:{s:prefix.'fence_text'} = 'example.toc'
    let g:{s:prefix.'fence_closing_text'} = 'end.toc'
    call s:Buffer(['# Earlier', '', 'Intro', '## Later', '### Child'])
    call cursor(3, 1)
    MdToc
    call assert_equal(['- [Earlier](#earlier)', '  - [Later](#later)',
          \ '    - [Child](#child)'], s:Links(), s:prefix.'formatting')
    call assert_equal('<!-- example.toc GFM -->', getline(4))
    call assert_true(index(getline(1, '$'), '<!-- end.toc -->') >= 0)
    MdTocRemove
    call assert_equal(['# Earlier', '', 'Intro', '## Later', '### Child'], getline(1, '$'))

    let g:{s:prefix.'dont_insert_fence'} = 1
    let g:{s:prefix.'cycle_list_item_markers'} = 1
    call s:Buffer(['Intro', '# Top', '## Child', '### Leaf'])
    MdToc
    call assert_equal(['+ [Top](#top)', '  * [Child](#child)',
          \ '    - [Leaf](#leaf)'], s:Links(), s:prefix.'cycling')
    call assert_equal([], filter(getline(1, '$'), 'v:val =~# ''<!--'''))

    let g:{s:prefix.'dont_insert_fence'} = 0
    let g:{s:prefix.'cycle_list_item_markers'} = 0
    let g:{s:prefix.'fence_hidden_markdown_style'} = 'GitLab'
    call s:Buffer(['Intro', '<!-- example.toc -->', 'Old', '<!-- end.toc -->', '# A / B'])
    MdTocUpdate
    call assert_equal(['- [A / B](#a-b)'], s:Links(), s:prefix.'style-less marker')
    MdTocRemove
    call assert_equal(['Intro', '# A / B'], getline(1, '$'))

    let g:{s:prefix.'auto_update_on_save'} = 1
    call s:Reload()
    call s:Buffer(['Intro', '<!-- example.toc GFM -->', 'Old', '<!-- end.toc -->', '# Saved'])
    let s:file = tempname().'.md'
    try
      execute 'write '.fnameescape(s:file)
      call assert_true(index(readfile(s:file), '- [Saved](#saved)') >= 0,
            \ s:prefix.'opt-in save update')
    finally
      call delete(s:file)
    endtry
  endfor

  call s:ClearOptions()
  let g:vmt_list_item_char = '-'
  let g:mdtoc_list_item_char = '+'
  let g:vmt_include_headings_before = 1
  let g:mdtoc_include_headings_before = 0
  let g:vmt_auto_update_on_save = 1
  let g:mdtoc_auto_update_on_save = 0
  let g:mdtoc_fence_text = 'new.toc'
  call s:Reload()
  call s:Buffer(['# Earlier', '', 'Intro', '# Later'])
  call cursor(3, 1)
  MdToc
  call assert_equal(['+ [Later](#later)'], s:Links(), 'new settings override old values')
  call assert_true(index(getline(1, '$'), '<!-- new.toc -->') >= 0,
        \ 'closing marker defaults to the effective opening marker')
  call setline(line('$'), '# Changed')
  let s:file = tempname().'.md'
  try
    execute 'write '.fnameescape(s:file)
    call assert_true(index(readfile(s:file), '+ [Later](#later)') >= 0,
          \ 'explicit zero disables legacy save updates')
  finally
    call delete(s:file)
  endtry

  call s:ClearOptions()
  call s:Reload()
  call s:Buffer(['Intro', '# Top', '## Child'])
  MdToc
  call assert_equal(['* [Top](#top)', '    * [Child](#child)'], s:Links(), 'default indentation')
  call assert_equal([], filter(keys(g:), 'v:val =~# ''^vmt_'''),
        \ 'using defaults does not create legacy settings')
catch
  call assert_report(v:exception.' at '.v:throwpoint)
endtry

if !empty(v:errors)
  call writefile(v:errors, '/tmp/mdtoc-options-test-errors')
  for s:error in v:errors | echomsg s:error | endfor
  cquit
endif
qa!
