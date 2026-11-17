" Legacy test entrypoint.
let s:root = fnamemodify(resolve(expand('<sfile>:p')), ':h:h')
execute 'source '.fnameescape(s:root.'/tests/toc.vim')
