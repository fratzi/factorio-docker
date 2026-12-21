#!/usr/bin/env bash
# Manual host command. The container never downloads or replaces the game.
set -euo pipefail
root=${1:-/opt/factorio}
case "$(uname -m)" in
  x86_64) platform=linux64; suffix=linux; bin=x64 ;;
  aarch64|arm64) platform=linux-arm64; suffix=linux-arm64; bin=arm64 ;;
  *) echo "Use a native amd64 or arm64 host." >&2; exit 1 ;;
esac
mkdir -p -- "$root"
root=$(cd -- "$root" && pwd -P)
[[ $root != / ]] || exit 1
stage=$(mktemp -d "$root/.headless.XXXXXXXX")
trap 'rm -rf -- "$stage"' EXIT

wget --https-only -O "$stage/game.tar.xz" "https://factorio.com/get-download/stable/headless/$platform"
wget --https-only -qO "$stage/checksums" https://www.factorio.com/download/sha256sums/
digest=$(sha256sum "$stage/game.tar.xz" | cut -d' ' -f1)
release=$(awk -v sha="$digest" -v platform="$suffix" '
  $1 == sha && $2 ~ ("^factorio-headless_" platform "_[0-9]+[.][0-9]+[.][0-9]+[.]tar[.]xz$") { print $2; exit }
' "$stage/checksums")
if [[ -z $release ]]; then
  echo "No official checksum matched the downloaded archive. The current install was left alone." >&2
  exit 1
fi
tar -xJf "$stage/game.tar.xz" --no-same-owner -C "$stage"
game="$stage/factorio"
[[ -x $game/bin/$bin/factorio && -f $game/data/base/info.json ]]
chmod -R a+rX "$game"
target="$root/headless"
if [[ -L $target || ( -e $target && ! -d $target ) ]]; then
  echo "Expected a normal directory at $target." >&2
  exit 1
fi
if [[ -d $target ]]; then
  # Only the previous game directory is moved. Never touch saves, mods or config.
  previous=$(mktemp -d "$root/headless.previous.XXXXXXXX")
  mv -T -- "$target" "$previous"
  if ! mv -T -- "$game" "$target"; then
    mv -T -- "$previous" "$target"
    exit 1
  fi
  echo "Previous game files retained in $previous"
else
  mv -T -- "$game" "$target"
fi
echo "Installed $release in $target"
