#!/bin/sh
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
vim_bin=${MDTOC_TEST_VIM:-vim}
"$vim_bin" -Nu NONE -i NONE -n -es -S "$repo/tests/toc.vim"
echo 'PASS: MdToc parsing, anchors, explicit writes, undo and legacy commands'
"$vim_bin" -Nu NONE -i NONE -n -es -S "$repo/tests/options.vim"
echo 'PASS: MdToc settings, legacy fallback and opt-in save updates'
