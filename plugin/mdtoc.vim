" MdToc: explicit Markdown tables of contents. Vim 8.2+, no dependencies.
if exists('g:loaded_mdtoc') || v:version < 802
    finish
endif
let g:loaded_mdtoc = 1
let g:loaded_MarkdownTocPlugin = 1

command! -nargs=? -complete=customlist,mdtoc#complete MdToc call mdtoc#generate(<q-args>)
command! MdTocUpdate call mdtoc#update()
command! MdTocRemove call mdtoc#remove()
" Compatibility with the previous local development name.
command! -nargs=? -complete=customlist,mdtoc#complete DocToc call mdtoc#generate(<q-args>)
command! DocTocUpdate call mdtoc#update()
command! DocTocRemove call mdtoc#remove()
command! GenTocGFM call mdtoc#generate('GFM')
command! GenTocGitLab call mdtoc#generate('GitLab')
command! GenTocRedcarpet call mdtoc#generate('Redcarpet')
command! GenTocMarked call mdtoc#generate('Marked')
command! GenTocModeline call mdtoc#modeline()
command! UpdateToc call mdtoc#update()
command! RemoveToc call mdtoc#remove()

augroup mdtoc_auto_update
    autocmd!
    if get(g:, 'vmt_auto_update_on_save', 0)
        autocmd BufWritePre *.md,*.mdown,*.mkd,*.mkdn,*.markdown,*.mdwn if !&diff | silent! MdTocUpdate | endif
    endif
augroup END
