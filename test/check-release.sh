#!/bin/sh
# Validate the proposed package against the archive's immutable releases.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
elpa=${ELPA_TOOLS:-"$root/../elpa"}
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
mkdir "$temp/source" "$temp/archive"
cp "$root/packages.json" "$root/makeel.el" "$temp/source"
cp "$elpa/docs/release-digests.json" "$temp/archive"
git -C "$temp/source" init -q
git -C "$temp/source" add .
git -C "$temp/source" -c user.email=test@localhost -c user.name=Test -c commit.gpgsign=false commit -qm candidate
python3 "$elpa/bin/packages.py" build --source "$temp/source" --output "$temp/archive" --publish >/dev/null
