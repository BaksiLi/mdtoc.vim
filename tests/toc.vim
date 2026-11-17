set nocompatible
set encoding=utf-8
let s:root = fnamemodify(resolve(expand('<sfile>:p')), ':h:h')
execute 'set runtimepath^='.fnameescape(s:root)
runtime plugin/mdtoc.vim
call assert_false(exists('*mdtoc#generate'), 'implementation stays unloaded before use')
call assert_equal(0, get(g:, 'vmt_auto_update_on_save', 0))
let g:vmt_list_indent_text = '  '

function! s:Buffer(lines) abort
  enew!
  setlocal modifiable filetype=markdown
  setlocal undolevels=-1
  call setline(1, a:lines)
  setlocal undolevels=1000
  call cursor(1, 1)
endfunction

function! s:Links() abort
  return filter(getline(1, '$'), 'v:val =~# ''^\s*[*+-] \[''')
endfunction

try
  call s:Buffer(['Intro', '', '# 你好！', '## 日本語の見出し', '## École',
        \ '## 반복', '#Not a heading', '####### Too deep', '  ## Indented ##',
        \ '## Literal###', '## [Link](https://example.invalid)', '', 'Setext', '------'])
  MdToc
  call assert_equal(['* [你好！](#你好)', '  * [日本語の見出し](#日本語の見出し)',
        \ '  * [École](#école)', '  * [반복](#반복)', '  * [Indented](#indented)',
        \ '  * [Literal###](#literal)', '  * [Link](#link)', '  * [Setext](#setext)'], s:Links())
  call assert_false(exists('g:GFMHeadingIds'), 'ordinary commands never create global slug state')

  call s:Buffer(['Intro', '````md', '# Hidden', '```', '# Still hidden', '````',
        \ '~~~', '# Also hidden', '~~~~', '<!--', '# Comment', '-->',
        \ '    # Indented code', '> # Quoted', '# Visible', '```', '# Unterminated'])
  GenTocGFM
  call assert_equal(['* [Visible](#visible)'], s:Links())

  call s:Buffer(['---', 'title: frontmatter', '# Metadata', '---', '', '# Visible'])
  call cursor(5, 1)
  MdToc
  call assert_equal(['* [Visible](#visible)'], s:Links())

  call s:Buffer(['# Repeat', '', 'Intro', '# Repeat', '# Repeat-1', '# Repeat'])
  call cursor(3, 1)
  MdToc
  call assert_equal(['* [Repeat](#repeat-1)', '* [Repeat-1](#repeat-1-1)',
        \ '* [Repeat](#repeat-2)'], s:Links(), 'anchors account for headings before the TOC')
  call s:Buffer(['Intro', '# Repeat'])
  MdToc
  call assert_equal(['* [Repeat](#repeat)'], s:Links(), 'slug counters are scoped to the document')

  let s:original = ['Intro', '<!-- vim-markdown-toc GFM -->', '',
        \ '* [Old](#old)', '', '<!-- vim-markdown-toc -->', '', '# New', '## Child', 'Body']
  call s:Buffer(s:original)
  call cursor(line('$'), 3)
  let @/ = 'keep search'
  let @" = 'keep yank'
  MdTocUpdate
  call assert_equal('Body', getline('.'))
  call assert_equal(3, col('.'))
  call assert_equal('keep search', @/)
  call assert_equal('keep yank', @")
  let s:tick = b:changedtick
  UpdateToc
  call assert_equal(s:tick, b:changedtick, 'an unchanged TOC causes no edit')
  normal! u
  call assert_equal(s:original, getline(1, '$'), 'one undo restores the whole TOC update')

  call s:Buffer(['Intro', '```md', '<!-- vim-markdown-toc GFM -->', 'Example',
        \ '<!-- vim-markdown-toc -->', '```', '<!-- vim-markdown-toc GFM -->',
        \ 'Old', '<!-- vim-markdown-toc -->', '# Real'])
  MdTocUpdate
  call assert_equal('Example', getline(4), 'marker examples in code stay untouched')
  call assert_equal(['* [Real](#real)'], s:Links())

  call s:Buffer(['Intro', '<!-- vim-markdown-toc GFM -->', 'Incomplete', '# Title'])
  let s:before = getline(1, '$')
  MdTocUpdate
  call assert_equal(s:before, getline(1, '$'), 'an incomplete marker pair is never deleted')
  call s:Buffer(['Intro', '<!-- vim-markdown-toc Unknown -->', 'Keep',
        \ '<!-- vim-markdown-toc -->', '# Title'])
  let s:before = getline(1, '$')
  MdTocUpdate
  call assert_equal(s:before, getline(1, '$'), 'an unsupported style is never deleted')
  call s:Buffer(['Intro', '<!-- vim-markdown-toc GFM -->', 'Keep',
        \ '<!-- vim-markdown-toc GFM -->', 'Nested', '<!-- vim-markdown-toc -->', '# Title'])
  let s:before = getline(1, '$')
  MdTocUpdate
  call assert_equal(s:before, getline(1, '$'), 'nested marker pairs are never guessed')
  call s:Buffer(['Intro', '# 你好 École 반복'])
  setlocal iskeyword=48-57
  MdToc
  call assert_equal(['* [你好 École 반복](#你好-école-반복)'], s:Links(),
        \ 'Unicode anchors do not depend on editor word-motion preferences')

  call s:Buffer(['Intro', '# A / B'])
  MdToc GitLab
  call assert_equal(['* [A / B](#a-b)'], s:Links())
  MdTocRemove
  call assert_equal(['Intro', '# A / B'], getline(1, '$'))
  GenTocMarked
  call assert_equal(['* [A / B](#a-/-b)'], s:Links())
  RemoveToc
  GenTocRedcarpet
  call assert_equal(['* [A / B](#a-b)'], s:Links())

  call s:Buffer(['Intro', '# Previous local name'])
  DocToc
  call assert_equal(['* [Previous local name](#previous-local-name)'], s:Links())
  call setline(line('$'), '# Renamed heading')
  DocTocUpdate
  call assert_equal(['* [Renamed heading](#renamed-heading)'], s:Links())
  DocTocRemove
  call assert_equal(['Intro', '# Renamed heading'], getline(1, '$'))

  let s:file = resolve(tempname()).'.md'
  call s:Buffer(s:original)
  execute 'write '.fnameescape(s:file)
  call assert_equal(s:original, readfile(s:file), 'save never updates generated text by default')
  call delete(s:file)
catch
  call assert_report(v:exception.' at '.v:throwpoint)
endtry

if !empty(v:errors)
  call writefile(v:errors, '/tmp/mdtoc-test-errors')
  for s:error in v:errors | echomsg s:error | endfor
  cquit
endif
qa!
