#!/usr/bin/env bash
# Checks tap-bump.sh against a synthetic formula and synthetic checksums.
# Run from anywhere: bash .github/scripts/tap-bump_test.sh
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

fail() { echo "tap-bump_test: $*" >&2; exit 1; }

# 64 hex digits made of one character, so every checksum here is obviously fake.
hex() { printf '%064d' 0 | tr 0 "$1"; }

# The formula shape of fathiraz/homebrew-tap at version $1 with checksums $2 (macOS) and $3 (Linux).
formula() {
  cat <<EOF
class Bloopsub < Formula
  desc "Google Pub/Sub emulator for local development"
  homepage "https://example.com/bloopsub/"

  if OS.mac?
    url "https://github.com/example/bloopsub/releases/download/v$1/bloopsub-v$1-macos-arm64", using: :nounzip
    sha256 "$2"
  else
    url "https://github.com/example/bloopsub/releases/download/v$1/bloopsub-v$1-linux-x86_64", using: :nounzip
    sha256 "$3"
  end

  version "$1"
  license "Apache-2.0"
end
EOF
}

# The checksum file a release publishes for version $1.
sums() {
  printf '%s  bloopsub-v%s-macos-arm64\n' "$(hex a)" "$1"
  printf '%s  bloopsub-v%s-linux-x86_64\n' "$(hex b)" "$1"
}

# The script must exit non-zero, say why on stderr and leave the file as it was.
expect_fail() {
  local name=$1 file=$2
  shift 2
  cp "$file" "$work/before"
  if bash "$here/tap-bump.sh" "$@" 2>"$work/err"; then fail "$name: expected a failure"; fi
  [ -s "$work/err" ] || fail "$name: failed without saying why"
  cmp -s "$file" "$work/before" || fail "$name: the file was changed"
}

formula 0.1.0 "$(hex 1)" "$(hex 2)" > "$work/formula.rb"
sums 0.1.2 > "$work/SHA256SUMS"
formula 0.1.2 "$(hex a)" "$(hex b)" > "$work/expected.rb"

# 1. It rewrites exactly the version, both URLs and both checksums.
bash "$here/tap-bump.sh" 0.1.2 "$work/SHA256SUMS" "$work/formula.rb"
cmp -s "$work/formula.rb" "$work/expected.rb" || fail "bump: the formula is not the expected one"

# 2. A second run for the same version changes nothing.
bash "$here/tap-bump.sh" 0.1.2 "$work/SHA256SUMS" "$work/formula.rb"
cmp -s "$work/formula.rb" "$work/expected.rb" || fail "repeat: the formula changed"

# 3. A formula without a version line is refused.
formula 0.1.0 "$(hex 1)" "$(hex 2)" | grep -v '^  version ' > "$work/noversion.rb"
expect_fail "no version line" "$work/noversion.rb" 0.1.2 "$work/SHA256SUMS" "$work/noversion.rb"

# 4. A checksum file without the Linux asset is refused.
formula 0.1.0 "$(hex 1)" "$(hex 2)" > "$work/formula.rb"
grep -v linux "$work/SHA256SUMS" > "$work/nolinux"
expect_fail "missing checksum" "$work/formula.rb" 0.1.2 "$work/nolinux" "$work/formula.rb"

# 5. A checksum that is not 64 hex digits is refused.
sed 's/^a*/aaaa/' "$work/SHA256SUMS" > "$work/short"
expect_fail "short checksum" "$work/formula.rb" 0.1.2 "$work/short" "$work/formula.rb"

# 5b. The same for the Linux checksum, which the macOS case above never reaches.
sed '/linux/s/^b*/bbbb/' "$work/SHA256SUMS" > "$work/shortlinux"
expect_fail "short linux checksum" "$work/formula.rb" 0.1.2 "$work/shortlinux" "$work/formula.rb"

# 5c. A url line that is neither asset must not pass its checksum line on to the asset before it.
formula 0.1.0 "$(hex 1)" "$(hex 2)" | awk '{ print } /macos-arm64/ { print "    url \"https://github.com/example/bloopsub/releases/download/v0.1.0/other-asset\", using: :nounzip" }' > "$work/strayurl.rb"
expect_fail "stray url line" "$work/strayurl.rb" 0.1.2 "$work/SHA256SUMS" "$work/strayurl.rb"

# 6. A version that is not X.Y.Z is refused, so nothing unexpected reaches the formula.
expect_fail "bad version" "$work/formula.rb" v0.1.2 "$work/SHA256SUMS" "$work/formula.rb"

echo "tap-bump_test: ok"
