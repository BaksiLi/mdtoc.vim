# MdToc.vim

Explicit Markdown tables of contents for Vim 8.2+. Pure Vimscript; no Node,
Python, language server or external command is needed at runtime.

MdToc continues BaksiLi's fork of Zhuang Ma's
[vim-markdown-toc](https://github.com/mzlogin/vim-markdown-toc).

## Use

- `:MdToc` inserts a GitHub-style TOC after the cursor, using later headings.
- `:MdToc GitLab` selects the GitLab profile; Redcarpet and Marked are also available.
- `:MdTocUpdate` refreshes the first existing marked TOC.
- `:MdTocRemove` removes that TOC.

Commands change the buffer only. Saving is explicit. An unchanged update does
nothing; a changed update is one undo step and preserves the view, search and
registers. Invalid or incomplete TOC markers are left untouched.

The old `GenTocGFM`, `GenTocGitLab`, `GenTocRedcarpet`, `GenTocMarked`,
`GenTocModeline`, `UpdateToc` and `RemoveToc` commands remain available.
The previous local `DocToc`, `DocTocUpdate` and `DocTocRemove` names are aliases.
Existing `<!-- vim-markdown-toc GFM -->` / `<!-- vim-markdown-toc -->` markers
stay compatible and remain the default, so renaming the plugin does not rewrite notes.

## Installation

With vim-plug:

```vim
Plug 'BaksiLi/mdtoc.vim', { 'for': 'markdown' }
```

For example, [Onesimus Vim](https://github.com/BaksiLi/Onesimus) includes
MdToc in its Markdown workflow: place the cursor below the document title,
run `:MdToc`, then save and press `<F5>` to preview. After changing headings,
run `:MdTocUpdate` before saving.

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
This scanner covers the document headings above; it is not a complete
CommonMark inline or container parser. Custom renderer anchors and complex
multiline HTML or heading constructs may need a renderer-specific adapter.

## Options

Legacy `g:vmt_*` options remain supported:

| Option | Default | Effect |
| --- | --- | --- |
| `vmt_auto_update_on_save` | `0` | Explicitly opt into TOC updates on save |
| `vmt_include_headings_before` | `0` | Include headings above the insertion point |
| `vmt_list_item_char` | `'*'` | List marker |
| `vmt_list_indent_text` | `''` | Empty uses effective `shiftwidth()` or tabs |
| `vmt_cycle_list_item_markers` | `0` | Cycle list markers by level |
| `vmt_dont_insert_fence` | `0` | Generate a list without update/remove markers |
| `vmt_fence_text` | `'vim-markdown-toc'` | Opening marker name |
| `vmt_fence_closing_text` | opening marker name | Closing marker name |
| `vmt_fence_hidden_markdown_style` | `''` | Profile for style-less legacy markers |

Set options before loading the plugin. There are no default mappings or
filetype overrides. Implementation code loads on the first TOC operation.

## Development

```sh
sh tests/run.sh
git diff --check
```

The behavior tests cover parsing, Unicode, duplicate anchors, marker safety,
legacy commands, explicit writes, unchanged updates, cursor/register preservation
and single-step undo. `python3 scripts/generate_unicode.py` regenerates the
portable Unicode category table; Python is a development tool only.

## License

MIT. Original work copyright Zhuang Ma; subsequent work by BaksiLi.
