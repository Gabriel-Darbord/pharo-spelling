#!/bin/sh
# Get the test files of Hunspell into external/hunspell/tests.
#
# They have the licences of Hunspell (MPL 1.1, GPL 2.0 and LGPL 2.1), so they
# are not in this repository, and external/ is in .gitignore. Only the folder
# `tests` is written to the disk. The commit is fixed: Git checks that the files
# are the ones of this commit.
set -eu

commit=8c69de14178133c8c6f0b57e28c1f34841337c14
folder=$(cd "$(dirname "$0")/.." && pwd)/external/hunspell

mkdir -p "$folder"
cd "$folder"
[ -d .git ] || git init --quiet
git config core.autocrlf false
git sparse-checkout set --no-cone '/tests/'
git fetch --quiet --depth 1 --filter=blob:none https://github.com/hunspell/hunspell.git "$commit"
git config remote.origin.url https://github.com/hunspell/hunspell.git
git config remote.origin.promisor true
git checkout --quiet --force --detach "$commit"
echo "$folder/tests: $(find tests -name '*.dic' | wc -l | tr -d ' ') dictionaries"
