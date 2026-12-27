#!/bin/sh
# Get dictionaries of LibreOffice into external/dictionaries.
#
#   scripts/fetch-dictionaries.sh en/en_US fr_FR/dictionaries/fr
#
# Without names it gets the six dictionaries that the page docs/conformance.md
# compares. A name is the path of the two files in
# https://github.com/LibreOffice/dictionaries, without `.aff` and `.dic`.
#
# Each dictionary has a licence of its own: see docs/dictionaries.md, and the
# README files that come with it. external/ is in .gitignore.
set -eu

commit=79195b017e6d70151337856c59e7d13d311d6630
address=https://raw.githubusercontent.com/LibreOffice/dictionaries/$commit
folder=$(cd "$(dirname "$0")/.." && pwd)/external/dictionaries

[ $# -gt 0 ] || set -- en/en_US fr_FR/dictionaries/fr de/de_DE_frami hu_HU/hu_HU it_IT/it_IT ru_RU/ru_RU

mkdir -p "$folder"
for name in "$@"; do
	for kind in aff dic; do
		curl --fail --silent --show-error --location --output "$folder/$(basename "$name").$kind" "$address/$name.$kind"
	done
	echo "$folder/$(basename "$name").aff"
done
