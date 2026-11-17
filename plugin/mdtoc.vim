" MdToc: explicit Markdown tables of contents. Vim 8.2+, no dependencies.
if exists('g:loaded_mdtoc') || v:version < 802
    finish
endif
let g:loaded_mdtoc = 1
let g:loaded_MarkdownTocPlugin = 1

command! -bar -nargs=? -complete=customlist,mdtoc#complete MdToc call mdtoc#generate(<q-args>)
command! -bar MdTocUpdate call mdtoc#update()
command! -bar MdTocRemove call mdtoc#remove()
" Compatibility with the previous local development name.
command! -bar -nargs=? -complete=customlist,mdtoc#complete DocToc call mdtoc#generate(<q-args>)
command! -bar DocTocUpdate call mdtoc#update()
command! -bar DocTocRemove call mdtoc#remove()
command! -bar GenTocGFM call mdtoc#generate('GFM')
command! -bar GenTocGitLab call mdtoc#generate('GitLab')
command! -bar GenTocRedcarpet call mdtoc#generate('Redcarpet')
command! -bar GenTocMarked call mdtoc#generate('Marked')
command! -bar GenTocModeline call mdtoc#modeline()
command! -bar UpdateToc call mdtoc#update()
command! -bar RemoveToc call mdtoc#remove()

augroup mdtoc_auto_update
    autocmd!
    if get(g:, 'mdtoc_auto_update_on_save', get(g:, 'vmt_auto_update_on_save', 0))
        autocmd BufWritePre *.md,*.mdown,*.mkd,*.mkdn,*.markdown,*.mdwn if !&diff | silent! MdTocUpdate | endif
    endif
augroup END
