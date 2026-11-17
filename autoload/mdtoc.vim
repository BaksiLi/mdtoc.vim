" MdToc implementation; loaded only when a command is used.
if !exists("g:vmt_auto_update_on_save")
    let g:vmt_auto_update_on_save = 0
endif

if !exists("g:vmt_dont_insert_fence")
    let g:vmt_dont_insert_fence = 0
endif

if !exists("g:vmt_fence_text")
    let g:vmt_fence_text = 'vim-markdown-toc'
endif

if !exists("g:vmt_fence_closing_text")
    let g:vmt_fence_closing_text = g:vmt_fence_text
endif

if !exists("g:vmt_fence_hidden_markdown_style")
    let g:vmt_fence_hidden_markdown_style = ''
endif

if !exists("g:vmt_list_item_char")
    let g:vmt_list_item_char = '*'
endif

if !exists("g:vmt_list_indent_text")
    let g:vmt_list_indent_text = ''
endif

if !exists("g:vmt_cycle_list_item_markers")
    let g:vmt_cycle_list_item_markers = 0
endif

if !exists("g:vmt_include_headings_before")
    let g:vmt_include_headings_before = 0
endif

let s:heading_ids = {}

let s:supportMarkdownStyles = ['GFM', 'Redcarpet', 'GitLab', 'Marked']

let s:GFM_STYLE_INDEX = 0
let s:REDCARPET_STYLE_INDEX = 1
let s:GITLAB_STYLE_INDEX = 2
let s:MARKED_STYLE_INDEX = 3

" Mark only code and frontmatter here; real TOC markers are HTML comments.
function! s:GetCodeSections()
    let l:blocked = {}
    let l:fence = ''
    let l:lines = getline(1, '$')
    let l:frontmatter = l:lines[0] ==# '---'
    for l:i in range(len(l:lines))
        let l:text = l:lines[l:i]
        if l:frontmatter
            let l:blocked[l:i + 1] = 1
            if l:i > 0 && l:text =~# '^\%(---\|\.\.\.\)\s*$'
                let l:frontmatter = 0
            endif
            continue
        endif
        if !empty(l:fence)
            let l:blocked[l:i + 1] = 1
            if l:text =~# '^ \{0,3}'.escape(l:fence[0], '~').'\{'.strlen(l:fence).',}\s*$'
                let l:fence = ''
            endif
            continue
        endif
        let l:opening = matchstr(l:text, '^ \{0,3}\zs\%(`\{3,}\|\~\{3,}\)')
        if !empty(l:opening)
            let l:info = strpart(l:text, matchend(l:text, '^ \{0,3}'.escape(l:opening, '~')))
            if l:opening[0] !=# '`' || l:info !~# '`'
                let l:fence = l:opening
                let l:blocked[l:i + 1] = 1
            endif
        elseif l:text =~# '^\%(    \|\t\| *[>]\)'
            let l:blocked[l:i + 1] = 1
        endif
    endfor
    return l:blocked
endfunction

function! s:GetHeadingLines()
    let l:headingLines = []
    let l:lines = getline(1, '$')
    let l:blocked = s:GetCodeSections()
    let l:comment = 0
    let l:i = 0
    while l:i < len(l:lines)
        let l:text = l:lines[l:i]
        let l:lnum = l:i + 1
        let l:i += 1
        if has_key(l:blocked, l:lnum) | continue | endif
        if l:comment
            if l:text =~# '-->' | let l:comment = 0 | endif
            continue
        endif
        if l:text =~# '^ \{0,3}<!--'
            let l:comment = l:text !~# '-->'
            continue
        endif
        if l:text =~# '^\%(    \|\t\| *[>]\)' || l:text =~# '^\s*$'
            continue
        endif
        let l:atx = matchlist(l:text, '^ \{0,3}\(#\{1,6}\)\%([ \t]\+\(.*\)\|$\)')
        if !empty(l:atx)
            let l:title = substitute(l:atx[2], '[ \t]\+#\+[ \t]*$', '', '')
            call add(l:headingLines, {'line': l:lnum, 'source': repeat('#', strlen(l:atx[1])).' '.trim(l:title)})
        elseif l:i < len(l:lines) && l:text !~# '^ *\%([-+*] \|[0-9]\+[.)] \|<\)'
            let l:underline = matchstr(l:lines[l:i], '^ \{0,3}\zs\%(=\+\|-\+\)\ze\s*$')
            if !empty(l:underline)
                call add(l:headingLines, {'line': l:lnum, 'source': (l:underline[0] ==# '=' ? '# ' : '## ').trim(l:text)})
                let l:i += 1
            endif
        endif
    endwhile
    return l:headingLines
endfunction

function! s:GetHeadingLevel(headingLine)
    return match(a:headingLine, '[^#]')
endfunction

function! s:GetHeadingLinkGFM(headingName)
    let l:headingLink = tolower(a:headingName)

    " \_^ : start of line
    " _\+ : one of more underscore _
    " \| : OR
    " _\+ : one of more underscore _
    " \_$ : end of line
    let l:headingLink = substitute(l:headingLink, "\\_^_\\+\\|_\\+\\_$", "", "g")
    " Unicode category data keeps this independent of regex engines and iskeyword.
    let l:headingLink = mdtoc#unicode#strip(l:headingLink)
    let l:headingLink = substitute(l:headingLink, " ", "-", "g")

    return s:UniqueHeadingLink(l:headingLink)
endfunction

function! s:UniqueHeadingLink(base)
    let l:link = a:base
    let l:suffix = 0
    while has_key(s:heading_ids, l:link)
        let l:suffix += 1
        let l:link = a:base.'-'.l:suffix
    endwhile
    let s:heading_ids[l:link] = 1
    return l:link
endfunction

" GitLab also collapses runs of hyphens before collision disambiguation.
function! s:GetHeadingLinkGitLab(headingName)
    let l:link = tolower(a:headingName)
    let l:link = substitute(l:link, '\_^_\+\|_\+\_$', '', 'g')
    let l:link = mdtoc#unicode#strip(l:link)
    let l:link = substitute(l:link, ' ', '-', 'g')
    let l:link = substitute(l:link, '-\{2,}', '-', 'g')
    return s:UniqueHeadingLink(l:link)
endfunction

function! s:GetHeadingLinkRedcarpet(headingName)
    let l:headingLink = tolower(a:headingName)

    let l:headingLink = substitute(l:headingLink, "<[^>]\\+>", "", "g")
    let l:headingLink = substitute(l:headingLink, "&", "&amp;", "g")
    let l:headingLink = substitute(l:headingLink, "\"", "&quot;", "g")
    let l:headingLink = substitute(l:headingLink, "'", "&#39;", "g")

    let l:headingLink = substitute(l:headingLink, "[ \\-&+\\$,/:;=?@\"#{}|\\^\\~\\[\\]`\\*()%.!']\\+", "-", "g")
    let l:headingLink = substitute(l:headingLink, "-\\{2,}", "-", "g")
    let l:headingLink = substitute(l:headingLink, "\\%^[\\-_]\\+\\|[\\-_]\\+\\%$", "", "g")

    return l:headingLink
endfunction

function! s:GetHeadingLinkMarked(headingName)
    let l:headingLink = tolower(a:headingName)

    let l:headingLink = substitute(l:headingLink, "[ ]\\+", "-", "g")

    return l:headingLink
endfunction

function! s:GetHeadingName(headingLine)
    let l:headingName = substitute(a:headingLine, '^#*\s*', "", "")
    let l:headingName = substitute(l:headingName, '\s\+#\+\s*$', "", "")
    let l:headingName = substitute(l:headingName, '<!--.\{-}-->', '', 'g')
    let l:headingName = substitute(l:headingName, '<[^>]\+>', '', 'g')
    let l:headingName = trim(l:headingName)

    let l:headingName = substitute(l:headingName, '\[\([^\[\]]*\)\]([^()]*)', '\1', "g")
    let l:headingName = substitute(l:headingName, '\[\([^\[\]]*\)\]\[[^\[\]]*\]', '\1', "g")

    return l:headingName
endfunction

function! s:GetHeadingLink(headingName, markdownStyle)
    if a:markdownStyle ==# s:supportMarkdownStyles[s:GFM_STYLE_INDEX]
        return <SID>GetHeadingLinkGFM(a:headingName)
    elseif a:markdownStyle ==# s:supportMarkdownStyles[s:REDCARPET_STYLE_INDEX]
        return <SID>GetHeadingLinkRedcarpet(a:headingName)
    elseif a:markdownStyle ==# s:supportMarkdownStyles[s:GITLAB_STYLE_INDEX]
        return <SID>GetHeadingLinkGitLab(a:headingName)
    elseif a:markdownStyle ==# s:supportMarkdownStyles[s:MARKED_STYLE_INDEX]
        return <SID>GetHeadingLinkMarked(a:headingName)
    endif
endfunction

function! s:GenToc(markdownStyle)
    call <SID>GenTocInner(a:markdownStyle, 0)
endfunction

function! s:RenderToc(markdownStyle, isModeline, after)
    if index(s:supportMarkdownStyles, a:markdownStyle) == -1
        echom "Unsupport markdown style: " . a:markdownStyle
        return []
    endif

    let l:headingLines = <SID>GetHeadingLines()
    let l:levels = []
    let l:listItemChars = [g:vmt_list_item_char]

    let l:previousIds = s:heading_ids
    let s:heading_ids = {}
    let l:headings = []
    try
      for heading in l:headingLines
        let l:name = <SID>GetHeadingName(heading.source)
        let l:link = <SID>GetHeadingLink(l:name, a:markdownStyle)
        if g:vmt_include_headings_before || heading.line > a:after
            call add(l:headings, {'name': l:name, 'link': l:link, 'level': <SID>GetHeadingLevel(heading.source)})
            call add(l:levels, <SID>GetHeadingLevel(heading.source))
        endif
      endfor
    finally
      let s:heading_ids = l:previousIds
    endtry
    if empty(l:headings)
        return []
    endif
    let l:result = []

    let l:minLevel = min(l:levels)

    if g:vmt_dont_insert_fence == 0
        call add(l:result, <SID>GetBeginFence(a:markdownStyle, a:isModeline))
    endif

    if g:vmt_cycle_list_item_markers == 1
        let l:listItemChars = ['*', '-', '+']
    endif

    let l:i = 0
    " a black line before toc
    call add(l:result, '')
    for heading in l:headings
        let l:headingName = heading.name
        let l:headingIndents = heading.level - l:minLevel
        let l:listItemChar = l:listItemChars[(heading.level + 1) % len(l:listItemChars)]
        let l:headingLink = heading.link

        let l:heading = repeat(s:GetIndentText(), l:headingIndents)
        let l:heading = l:heading . l:listItemChar
        let l:heading = l:heading . " [" . l:headingName . "]"
        let l:heading = l:heading . "(#" . l:headingLink . ")"

        call add(l:result, l:heading)

        let l:i += 1
    endfor

    " a blank line after toc to avoid effect typo of content below
    call add(l:result, '')

    if g:vmt_dont_insert_fence == 0
        call add(l:result, <SID>GetEndFence())
    endif
    return l:result
endfunction

function! s:GenTocInner(markdownStyle, isModeline)
    let l:toc = s:RenderToc(a:markdownStyle, a:isModeline, line('.'))
    if !empty(l:toc)
        call append(line('.'), l:toc)
    endif
endfunction

function! s:GetIndentText()
    if !empty(g:vmt_list_indent_text)
        return g:vmt_list_indent_text
    endif
    if &expandtab
        return repeat(" ", shiftwidth())
    else
        return "\t"
    endif
endfunction

function! s:GetBeginFence(markdownStyle, isModeline)
    if a:isModeline != 0
        return "<!-- " . g:vmt_fence_text . " -->"
    else
        return "<!-- ". g:vmt_fence_text . " " . a:markdownStyle . " -->"
    endif
endfunction

function! s:GetEndFence()
    return "<!-- " . g:vmt_fence_closing_text . " -->"
endfunction

function! s:GetBeginFencePattern(isModeline)
    if a:isModeline != 0
        return "^\\s*<!-- " . escape(g:vmt_fence_text, '\\.^$~[]*') . " -->\\s*$"
    else
        return "^\\s*<!-- " . escape(g:vmt_fence_text, '\\.^$~[]*') . " \\([[:alpha:]]\\+\\)\\? \\?-->\\s*$"
    endif
endfunction

function! s:GetEndFencePattern()
    return "^\\s*<!-- " . escape(g:vmt_fence_closing_text, '\\.^$~[]*') . " -->\\s*$"
endfunction

function! s:GetMarkdownStyleInModeline()
    let l:myFileType = &filetype
    let l:lst = split(l:myFileType, "\\.")
    if len(l:lst) == 2 && l:lst[1] ==# "markdown"
        return l:lst[0]
    else
        return "Unknown"
    endif
endfunction

function! s:UpdateToc()
    let l:winview = winsaveview()
    let [l:style, l:first, l:last, l:modeline] = s:DeleteExistingToc(1)
    if index(s:supportMarkdownStyles, l:style) < 0 | return | endif
    let l:new = s:RenderToc(l:style, l:modeline, l:last)
    if empty(l:new)
        let l:new = [s:GetBeginFence(l:style, l:modeline), '', s:GetEndFence()]
    endif
    if getline(l:first, l:last) ==# l:new | return | endif
    let l:oldCount = l:last - l:first + 1
    let l:shared = min([l:oldCount, len(l:new)])
    call setline(l:first, l:new[:l:shared - 1])
    if len(l:new) > l:shared
        undojoin
        call append(l:last, l:new[l:shared:])
    elseif l:oldCount > l:shared
        undojoin
        call deletebufline(bufnr('%'), l:first + l:shared, l:last)
    endif
    let l:delta = len(l:new) - l:oldCount
    if l:winview.lnum > l:last
        let l:winview.lnum += l:delta
        let l:winview.topline = max([1, l:winview.topline + l:delta])
    endif
    call winrestview(l:winview)
endfunction

function! s:DeleteExistingToc(...)
    let l:view = winsaveview()
    let l:style = s:GetMarkdownStyleInModeline()
    let l:modeline = index(s:supportMarkdownStyles, l:style) >= 0
    let l:begin = s:GetBeginFencePattern(l:modeline)
    let l:end = s:GetEndFencePattern()
    let l:blocked = s:GetCodeSections()
    let l:first = -1
    let l:last = -1
    try
        for l:i in range(1, line('$'))
            if has_key(l:blocked, l:i) | continue | endif
            let l:text = getline(l:i)
            if l:first < 0
                let l:match = matchlist(l:text, l:begin)
                if !empty(l:match)
                    let l:first = l:i
                    if !l:modeline | let l:style = l:match[1] | endif
                endif
            elseif l:text =~# l:end
                let l:last = l:i
                break
            elseif l:text =~# l:begin
                echom 'MdToc: nested opening marker; no changes made'
                return ['', -1, -1, 0]
            endif
        endfor
        if l:first < 0 || l:last < 0
            echom 'MdToc: no complete TOC marker pair found'
            return ['', -1, -1, 0]
        endif
        if empty(l:style)
            let l:style = g:vmt_fence_hidden_markdown_style
            let l:modeline = 1
        endif
        if index(s:supportMarkdownStyles, l:style) < 0
            echom 'MdToc: unsupported TOC style; no changes made'
            return ['', -1, -1, 0]
        endif
        if !get(a:000, 0, 0)
            call deletebufline(bufnr('%'), l:first, l:last)
            if l:view.lnum > l:last
                let l:view.lnum -= l:last - l:first + 1
                let l:view.topline = max([1, l:view.topline - (l:last - l:first + 1)])
            endif
        endif
        return [l:style, l:first, l:last, l:modeline]
    finally
        call winrestview(l:view)
    endtry
endfunction

function! mdtoc#generate(style) abort
    call s:GenToc(empty(a:style) ? 'GFM' : a:style)
endfunction

function! mdtoc#update() abort
    call s:UpdateToc()
endfunction

function! mdtoc#remove() abort
    call s:DeleteExistingToc()
endfunction

function! mdtoc#modeline() abort
    call s:GenTocInner(s:GetMarkdownStyleInModeline(), 1)
endfunction

function! mdtoc#complete(lead, line, pos) abort
    return filter(copy(s:supportMarkdownStyles), 'stridx(v:val, a:lead) == 0')
endfunction
