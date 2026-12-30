# MdToc.vim

**Explicit Markdown tables of contents for Vim, in pure Vimscript.**

Requires Vim 8.2+ with no external runtime dependencies.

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

## Install

With [vim-plug](https://github.com/junegunn/vim-plug):

```vim
Plug 'BaksiLi/mdtoc.vim', { 'for': 'markdown' }
```

With Vim's native packages (run `:helptags ALL` once if needed):

```sh
git clone https://github.com/BaksiLi/mdtoc.vim.git ~/.vim/pack/plugins/start/mdtoc.vim
```

## Use

| Command | Action |
| --- | --- |
| `:MdToc [profile]` | Insert a TOC after the cursor (`GFM` default; also `GitLab`, `Redcarpet`, `Marked`) |
| `:MdTocUpdate` | Refresh the first existing marked TOC |
| `:MdTocRemove` | Remove that TOC |

Commands edit the buffer only; save when ready. An unchanged update is a no-op,
and a changed update is one undo step that preserves view, search and
registers. No keys are mapped, and implementation code loads on first use. See
`:help mdtoc` for the full reference.

## Headings and anchors

Scans top-level ATX and single-line Setext headings while skipping code blocks,
block quotes, frontmatter and HTML comments. Anchors preserve Unicode letters,
marks and numbers (including CJK) independently of `'iskeyword'`, and resolve
duplicate suffixes across the whole buffer. It is a focused heading scanner
rather than a full CommonMark parser; see `:help mdtoc-headings`.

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

Set `g:mdtoc_auto_update_on_save = 1` before loading to update on save; all
other options are read on demand. Legacy `g:vmt_*` options, `GenToc*` /
`DocToc*` aliases and `<!-- vim-markdown-toc -->` markers continue to work
(`:help mdtoc-compatibility`).

## Development

```sh
sh tests/run.sh
git diff --check
```

Set `MDTOC_TEST_VIM` to choose a Vim binary. `python3 scripts/generate_unicode.py`
regenerates the Unicode category table during development (Python is not used
at runtime).

## License

MIT. Based on [mzlogin/vim-markdown-toc](https://github.com/mzlogin/vim-markdown-toc).
See [LICENSE](LICENSE).

## Related

[MdToc.vim](https://github.com/BaksiLi/mdtoc.vim) writes Markdown tables of contents,
[WebPreview.vim](https://github.com/BaksiLi/webpreview.vim) previews Markdown and LaTeX in the browser, and
[TeXinsitu.vim](https://github.com/BaksiLi/texinsitu.vim) renders TeX math inside Vim. Each works on its own.
They grew out of [Onesimus Vim](https://github.com/BaksiLi/Onesimus), a Vim distribution for scientific writing.
