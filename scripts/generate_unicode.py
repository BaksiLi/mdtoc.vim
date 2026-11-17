"""Regenerate the runtime-independent Unicode letter/mark/number ranges."""
from pathlib import Path
import unicodedata

root = Path(__file__).resolve().parents[1]
path = root / "autoload/mdtoc/unicode.vim"
suffix = path.read_text().split("function! s:IsWord", 1)[1]
ranges = []
start = None
for codepoint in range(128, 0x110001):
    word = (codepoint < 0x110000
            and unicodedata.category(chr(codepoint))[0] in "LMN")
    if word and start is None:
        start = codepoint
    if not word and start is not None:
        ranges.append((start, codepoint - 1))
        start = None
lines = [
    f'" Generated from Unicode {unicodedata.unidata_version} letter, mark and number categories.',
    '" Independent of iskeyword and the Unicode categories known by the Vim build.',
    "let s:ranges = [",
]
for offset in range(0, len(ranges), 5):
    entries = ", ".join(f"[0x{first:x}, 0x{last:x}]"
                        for first, last in ranges[offset:offset + 5])
    lines.append("      \\ " + entries + ",")
lines.extend(["      \\ ]", "", "function! s:IsWord" + suffix])
path.write_text("\n".join(lines))
