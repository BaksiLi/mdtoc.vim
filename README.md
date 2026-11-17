# MdToc

Explicit Markdown tables of contents for Vim 8.2+, in pure Vimscript.

Place the cursor below the title and run `:MdToc`:

```markdown
# Notes
<!-- vim-markdown-toc GFM -->

* [Getting started](#getting-started)
  * [你好](#你好)

<!-- vim-markdown-toc -->
## Getting started
### 你好
```

## Installation

vim-plug: `Plug 'BaksiLi/mdtoc.vim', { 'for': 'markdown' }`

Vim native packages: `git clone https://github.com/BaksiLi/mdtoc.vim.git ~/.vim/pack/plugins/start/mdtoc.vim`

## Use

- `:MdToc` inserts a GitHub-style TOC after the cursor, using later headings.
- `:MdToc GitLab` selects GitLab anchors; Redcarpet and Marked are also available.
- `:MdTocUpdate` refreshes the first existing marked TOC.
- `:MdTocRemove` removes that TOC.

Commands change the buffer only. Save when ready. An unchanged update does
nothing; a changed update is one undo step and preserves the view, search and
registers. Invalid or incomplete TOC markers are left untouched.

There are no default mappings or filetype overrides. Implementation code loads
on the first TOC operation; no Node, Python or external command is needed at
runtime. See `:help mdtoc` for the full reference. If native package help is not
yet indexed, run `:helptags ALL` once.

## Headings and anchors

The scanner handles top-level ATX headings (one to six hashes followed by
whitespace) and single-line Setext headings. It excludes indented and fenced
code, quoted headings, frontmatter and HTML comments. Backtick and tilde
fences may be longer than three characters; an unmatched fence extends to EOF.
Marker examples inside code are not treated as editable TOCs.

GitHub/GitLab-style anchors retain Unicode letters, marks and numbers,
including Chinese, Japanese and Korean, independently of `iskeyword`.
Duplicate anchors account for headings before the insertion point and for
literal numeric-suffix collisions. Counters never leak between buffers.
Inline links use their labels; inline HTML tags and comments are removed.
This is a focused heading scanner, not a complete CommonMark parser. Custom
renderer anchors and complex multiline HTML or heading constructs may need
a renderer-specific adapter.

## Options

| Option | Default | Effect |
| --- | --- | --- |
| `g:mdtoc_auto_update_on_save` | `0` | Opt into TOC updates on save |
| `g:mdtoc_include_headings_before` | `0` | Include headings above the insertion point |
| `g:mdtoc_list_item_char` | `'*'` | List marker |
| `g:mdtoc_list_indent_text` | `''` | Empty uses effective `shiftwidth()` or tabs |
| `g:mdtoc_cycle_list_item_markers` | `0` | Cycle list markers by level |
| `g:mdtoc_dont_insert_fence` | `0` | Generate a list without update/remove markers |
| `g:mdtoc_fence_text` | `'vim-markdown-toc'` | Opening marker name |
| `g:mdtoc_fence_closing_text` | opening marker name | Closing marker name |
| `g:mdtoc_fence_hidden_markdown_style` | `''` | Profile for style-less legacy markers |

For automatic updates, set `let g:mdtoc_auto_update_on_save = 1` before loading
the plugin. Other options are read when a command runs.

## Compatibility

Existing `g:vmt_*` options still work; the corresponding `g:mdtoc_*` option
takes precedence. `GenTocGFM`, `GenTocGitLab`, `GenTocRedcarpet`, `GenTocMarked`,
`GenTocModeline`, `UpdateToc` and `RemoveToc` remain available, as do the earlier
`DocToc`, `DocTocUpdate` and `DocTocRemove` aliases. Existing
`<!-- vim-markdown-toc GFM -->` / `<!-- vim-markdown-toc -->` markers remain
the default. Updating a document does not require converting its markers.

Unlike the original plugin, MdToc updates only on command by default. Existing
users who prefer updates on save can enable `g:mdtoc_auto_update_on_save`.

## Development

```sh
sh tests/run.sh
git diff --check
```

Set `MDTOC_TEST_VIM` to choose a Vim executable; the default is `vim`. The
behavior tests cover parsing, Unicode, duplicate anchors, marker safety,
compatibility, settings, explicit writes, unchanged updates, view/register
preservation and single-step undo. `python3 scripts/generate_unicode.py`
regenerates the portable Unicode category table; use Python with Unicode 17.0
data. Python is a development tool only.

## License

MIT. Based on [mzlogin/vim-markdown-toc](https://github.com/mzlogin/vim-markdown-toc).
See [LICENSE](LICENSE).

## Related

MdToc is one of a small family of Vim plugins for writing: [MdToc.vim](https://github.com/BaksiLi/mdtoc.vim), [WebPreview.vim](https://github.com/BaksiLi/webpreview.vim) and [TeXinsitu.vim](https://github.com/BaksiLi/texinsitu.vim). Each works on its own. They were developed together in [Onesimus Vim](https://github.com/BaksiLi/Onesimus), a Vim distribution for scientific writing, which shows them combined.
