#!/bin/sh
# Installs or updates zeus:  curl -fsSL https://raw.githubusercontent.com/SofianeHamlaoui/zeus/main/install.sh | sh
#   ZEUS_VERSION=v1.0.0   a given version instead of the latest
#   ZEUS_BIN=/some/dir    where to put it (default: /usr/local/bin for root, ~/.local/bin for others)
set -eu

fail() { echo "zeus: $*" >&2; exit 1; }

get() {
  if command -v curl >/dev/null; then curl -fsSL --retry 2 -o "$2" "$1"
  elif command -v wget >/dev/null; then wget -qO "$2" "$1"
  else fail "curl or wget is needed"; fi || fail "$1 could not be downloaded"
}

sum() {
  if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

# In a function, so that a download cut halfway runs nothing.
main() {
  case $(uname -s) in
    Linux) os=linux ;;
    Darwin) os=darwin ;;
    *) fail "only Linux and macOS are supported. On Windows, use WSL." ;;
  esac
  case $(uname -m) in
    x86_64 | amd64) arch=amd64 ;;
    aarch64 | arm64) arch=arm64 ;;
    armv6* | armv7* | armv8l) arch=arm ;;
    *) fail "$(uname -m) is not supported" ;;
  esac
  file=zeus-$os-$arch

  from=https://github.com/SofianeHamlaoui/zeus/releases
  if [ -n "${ZEUS_VERSION:-}" ]; then from=$from/download/$ZEUS_VERSION; else from=$from/latest/download; fi
  from=${ZEUS_FROM:-$from}

  if [ -n "${ZEUS_BIN:-}" ]; then bin=$ZEUS_BIN
  elif [ "$(id -u)" = 0 ]; then bin=/usr/local/bin
  else bin=$HOME/.local/bin; fi

  mkdir -p "$bin"
  work=$(mktemp -d)
  trap 'rm -r "$work"' EXIT
  get "$from/SHA256SUMS" "$work/SHA256SUMS"
  get "$from/$file" "$work/zeus"
  want=$(sed -n "s/^\([0-9a-f]\{64\}\)  $file\$/\1/p" "$work/SHA256SUMS")
  [ -n "$want" ] || fail "$file is not in this version"
  [ "$(sum "$work/zeus")" = "$want" ] || fail "the download is damaged: nothing was installed"

  chmod 755 "$work/zeus"
  # Next to its place first, so that a running zeus is replaced in one step
  cp "$work/zeus" "$bin/.zeus.new" || fail "cannot write to $bin"
  mv -f "$bin/.zeus.new" "$bin/zeus"
  version=$("$bin/zeus" version) || fail "$bin/zeus does not run here"
  echo "$version is installed in $bin"
  case ":$PATH:" in
    *":$bin:"* | *":$bin/:"*) ;;
    *) echo "Add it to your PATH, in ~/.profile or ~/.zshrc:  export PATH=\"$bin:\$PATH\"" ;;
  esac
}

main
