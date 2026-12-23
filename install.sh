#!/bin/sh
# Installs mp, then runs it with any arguments given:
#   curl -fsSL https://github.com/chenhunghan/meat-proxy/releases/latest/download/install.sh | sh
#   curl -fsSL .../install.sh | sh -s -- trust alice mp1...
set -eu

base=${MP_RELEASE:-https://github.com/chenhunghan/meat-proxy/releases/latest/download}
bin=${MP_BIN:-$HOME/.local/bin}

die() { printf '🍖 %s\n' "$*" >&2; exit 1; }

target() {
  case "$(uname -s)" in
    Darwin)
      # Under Rosetta uname reports x86_64 on Apple Silicon.
      [ "$(uname -m)" = arm64 ] || [ "$(sysctl -n hw.optional.arm64 2>/dev/null)" = 1 ] ||
        die "mp does not run on Intel Macs yet"
      echo macos-arm64 ;;
    Linux)
      case "$(uname -m)" in
        x86_64) echo linux-x86_64 ;;
        aarch64 | arm64) echo linux-arm64 ;;
        *) die "mp does not run on $(uname -m) yet" ;;
      esac ;;
    MINGW* | MSYS* | CYGWIN*) die "mp does not run on Windows yet" ;;
    *) die "mp does not run on $(uname -s) yet" ;;
  esac
}

# No --retry: with it, the curl of macOS 27 reports success after a 404.
fetch() { curl -fsSL "$base/$1" -o "$tmp/$1" && [ -s "$tmp/$1" ] || die "could not download $base/$1"; }

sha256() { if command -v sha256sum >/dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }

# Everything runs from main, so a download cut short does nothing.
main() {
  file=mp-$(target).tar.gz
  mkdir -p "$bin"
  tmp=$(mktemp -d "$bin/.mp-install.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM

  fetch "$file"
  fetch SHA256SUMS
  want=$(awk -v f="$file" '$2 == f { print $1 }' "$tmp/SHA256SUMS")
  [ -n "$want" ] && [ "$want" = "$(sha256 "$tmp/$file")" ] || die "the download is damaged; nothing was installed"

  tar -xzf "$tmp/$file" -C "$tmp" mp
  chmod 755 "$tmp/mp"
  # curl does not quarantine files, but other download tools do.
  [ "$(uname -s)" != Darwin ] || xattr -d com.apple.quarantine "$tmp/mp" 2>/dev/null || true
  "$tmp/mp" skill >/dev/null || die "mp does not run on this system; nothing was installed"
  mv -f "$tmp/mp" "$bin/mp"
  rm -rf "$tmp"
  trap - EXIT

  printf '🍖 installed %s\n' "$bin/mp"
  mp=mp
  case ":$PATH:" in
    *":$bin:"*) ;;
    *)
      mp=$bin/mp
      printf '🍖 add it to your PATH: export PATH="%s:$PATH"\n' "$bin" ;;
  esac
  if [ $# -gt 0 ]; then "$bin/mp" "$@"; fi
  printf '🍖 now tell your agent: run `%s skill` and install it\n' "$mp"
}

main "$@"
