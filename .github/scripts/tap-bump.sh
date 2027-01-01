#!/usr/bin/env bash
# Points the Homebrew formula at the release vVERSION.
# Usage: tap-bump.sh VERSION SHA256SUMS FORMULA
#
# It rewrites the version line, the macOS and Linux url lines and the two sha256 lines, and nothing else. Each must
# be found exactly once and each checksum must be listed in SHA256SUMS exactly once as 64 hex digits; otherwise it
# says why on stderr, exits 1 and leaves FORMULA as it was. Running it twice for one version changes nothing.
set -euo pipefail

die() { echo "tap-bump: $*" >&2; exit 1; }

[ "$#" -eq 3 ] || die "usage: tap-bump.sh VERSION SHA256SUMS FORMULA"
version=$1 sums=$2 formula=$3
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "the version must be X.Y.Z, got '$version'"
[ -f "$sums" ] || die "no such checksum file: $sums"
[ -f "$formula" ] || die "no such formula: $formula"

sum_of() {
  local asset=$1 found
  found=$(awk -v a="$asset" '{ n = $2; sub(/^\*/, "", n) } n == a { print $1 }' "$sums")
  [[ "$found" =~ ^[0-9a-f]{64}$ ]] || die "$sums must list $asset exactly once with a 64-digit checksum"
  printf '%s' "$found"
}
mac=$(sum_of "bloopsub-v$version-macos-arm64")
linux=$(sum_of "bloopsub-v$version-linux-x86_64")

out=$(mktemp)
trap 'rm -f "$out"' EXIT

awk -v ver="$version" -v mac="$mac" -v linux="$linux" '
  /^[ \t]*version "/ { if (sub(/version "[^"]*"/, "version \"" ver "\"")) v++ }
  /^[ \t]*url "/ {
    which = ""
    if (sub(/download\/v[0-9]+\.[0-9]+\.[0-9]+\/bloopsub-v[0-9]+\.[0-9]+\.[0-9]+-macos-arm64"/,
            "download/v" ver "/bloopsub-v" ver "-macos-arm64\"")) { um++; which = "m" }
    else if (sub(/download\/v[0-9]+\.[0-9]+\.[0-9]+\/bloopsub-v[0-9]+\.[0-9]+\.[0-9]+-linux-x86_64"/,
                 "download/v" ver "/bloopsub-v" ver "-linux-x86_64\"")) { ul++; which = "l" }
  }
  /^[ \t]*sha256 "/ && which != "" {
    sum = (which == "m") ? mac : linux
    if (sub(/sha256 "[0-9a-f]+"/, "sha256 \"" sum "\"")) { if (which == "m") sm++; else sl++ }
    which = ""
  }
  { print }
  END {
    if (v != 1 || um != 1 || ul != 1 || sm != 1 || sl != 1) {
      printf "tap-bump: found version=%d url(macos)=%d url(linux)=%d sha256(macos)=%d sha256(linux)=%d, expected 1 of each\n",
             v, um, ul, sm, sl > "/dev/stderr"
      exit 1
    }
  }
' "$formula" > "$out" || die "$formula does not have the expected shape; it was not changed"

cmp -s "$out" "$formula" || cat "$out" > "$formula"
