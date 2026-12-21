#!/usr/bin/env bats

# Use a tiny local archive and record the selected URL without accessing the network.
setup() {
  export INSTALLER="$BATS_TEST_DIRNAME/../../install-headless.sh"
  export DEST="$BATS_TEST_TMPDIR/server" FAKE="$BATS_TEST_TMPDIR/download"
  export PATH="$BATS_TEST_TMPDIR:$PATH"
  mkdir -p "$FAKE/factorio/bin/x64" "$FAKE/factorio/data/base"
  touch "$FAKE/factorio/bin/x64/factorio" "$FAKE/factorio/data/base/info.json"
  chmod +x "$FAKE/factorio/bin/x64/factorio"
  tar -cJf "$FAKE/game.tar.xz" -C "$FAKE" factorio
  sha256sum "$FAKE/game.tar.xz" | sed 's|  .*|  factorio-headless_linux_2.1.28.tar.xz|' > "$FAKE/checksums"
  printf '#!/bin/sh\necho x86_64\n' > "$BATS_TEST_TMPDIR/uname"
  cat > "$BATS_TEST_TMPDIR/wget" <<'STUB'
#!/bin/bash
target=${@: -2:1}
case "${!#}" in
  https://www.factorio.com/download/sha256sums/) cp "$FAKE/checksums" "$target" ;;
  *) echo "${!#}" > "$FAKE/url"; cp "$FAKE/game.tar.xz" "$target" ;;
esac
STUB
  chmod +x "$BATS_TEST_TMPDIR/"{uname,wget}
}

@test "noninteractive installs default to stable and preserve saves on a channel change" {
  bash "$INSTALLER" "$DEST" </dev/null
  grep -Fxq 'https://factorio.com/get-download/stable/headless/linux64' "$FAKE/url"
  mkdir "$DEST/saves"
  touch "$DEST/saves/world.zip"
  bash "$INSTALLER" "$DEST" experimental
  grep -Fxq 'https://factorio.com/get-download/experimental/headless/linux64' "$FAKE/url"
  [ -f "$DEST/saves/world.zip" ]
  [ -x "$DEST/headless/bin/x64/factorio" ]
}

@test "the terminal menu shows both URLs and selects Experimental" {
  run script -qec 'bash "$INSTALLER" "$DEST"' /dev/null <<< ''
  [ "$status" -eq 0 ]
  grep -Fxq 'https://factorio.com/get-download/stable/headless/linux64' "$FAKE/url"
  run script -qec 'bash "$INSTALLER" "$DEST"' /dev/null <<< 2
  [ "$status" -eq 0 ]
  [[ "$output" == *"Stable (https://factorio.com/get-download/stable/headless/linux64)"* ]]
  [[ "$output" == *"Experimental (https://factorio.com/get-download/experimental/headless/linux64)"* ]]
  grep -Fxq 'https://factorio.com/get-download/experimental/headless/linux64' "$FAKE/url"
}

@test "invalid input and a missing checksum leave the previous installation untouched" {
  run bash "$INSTALLER" "$DEST" invalid
  [ "$status" -eq 2 ]
  [ ! -e "$DEST" ]
  mkdir -p "$DEST/headless"
  touch "$DEST/headless/previous"
  : > "$FAKE/checksums"
  run bash "$INSTALLER" "$DEST" experimental
  [ "$status" -ne 0 ]
  [ -f "$DEST/headless/previous" ]
}

@test "ARM64 uses its own download link and rejects an x64 archive" {
  printf '#!/bin/sh\necho aarch64\n' > "$BATS_TEST_TMPDIR/uname"
  run bash "$INSTALLER" "$DEST" experimental
  [ "$status" -ne 0 ]
  grep -Fxq 'https://factorio.com/get-download/experimental/headless/linux-arm64' "$FAKE/url"
  [ ! -e "$DEST/headless" ]
}
