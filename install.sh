#!/bin/sh
# Installs the devcorner program for this machine:
#
#   curl -fsSL https://devcorner.devcorner.workers.dev/install.sh | sh
#
# It picks the program for macOS or Linux on Arm or Intel from the newest
# release of devcornercom/devcorner-launcher, checks it against the release's
# SHA256SUMS, and puts it at ~/.local/bin/devcorner, with no sudo. Once
# installed, `devcorner update` keeps it current. DEVCORNER_RELEASES names
# another place to fetch the release from, as a mirror's address or a test's.
set -eu

releases="${DEVCORNER_RELEASES:-https://github.com/devcornercom/devcorner-launcher/releases/latest/download}"
bin="$HOME/.local/bin"

fail() {
  echo "devcorner install: $*" >&2
  exit 1
}

case "$(uname -s)" in
Darwin) os=darwin ;;
Linux) os=linux ;;
*) fail "devcorner runs on macOS and Linux, not $(uname -s)." ;;
esac
case "$(uname -m)" in
x86_64 | amd64) arch=x64 ;;
arm64 | aarch64) arch=arm64 ;;
*) fail "devcorner runs on Arm and Intel processors, not $(uname -m)." ;;
esac
# A shell under Rosetta on Apple silicon reports x86_64: take the Arm program.
if [ "$os" = darwin ] && [ "$arch" = x64 ] &&
  [ "$(sysctl -n sysctl.proc_translated 2>/dev/null || true)" = 1 ]; then
  arch=arm64
fi
file="devcorner-$os-$arch"

if command -v curl >/dev/null 2>&1; then
  download() { curl -fsSL --retry 2 -o "$2" "$1"; }
elif command -v wget >/dev/null 2>&1; then
  download() { wget -q -O "$2" "$1"; }
else
  fail "curl or wget is needed to download devcorner."
fi
if command -v sha256sum >/dev/null 2>&1; then
  sha256() { sha256sum "$1" | cut -d ' ' -f 1; }
elif command -v shasum >/dev/null 2>&1; then
  sha256() { shasum -a 256 "$1" | cut -d ' ' -f 1; }
else
  fail "sha256sum or shasum is needed to check devcorner's download."
fi

mkdir -p "$bin"
# In the folder it is installed to, so the last step is a rename there.
tmp="$(mktemp -d "$bin/.devcorner-install.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT

download "$releases/SHA256SUMS" "$tmp/SHA256SUMS" ||
  fail "could not download $releases/SHA256SUMS."
download "$releases/$file" "$tmp/$file" ||
  fail "could not download $releases/$file."
want="$(awk -v file="$file" '$2 == file { print $1 }' "$tmp/SHA256SUMS")"
[ -n "$want" ] || fail "the release has no $file."
[ "$(sha256 "$tmp/$file")" = "$want" ] ||
  fail "$file does not match the release's checksum; nothing was installed."

chmod 755 "$tmp/$file"
version="$("$tmp/$file" version </dev/null)" || fail "$file does not run on this machine."
mv -f "$tmp/$file" "$bin/devcorner"

echo "$version is installed at $bin/devcorner."
case ":$PATH:" in
*":$bin:"*) ;;
*) echo "Add $bin to your PATH, as: export PATH=\"$bin:\$PATH\"" ;;
esac
echo "Next, sign this machine in: devcorner login"
