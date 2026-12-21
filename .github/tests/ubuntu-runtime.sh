#!/usr/bin/env bash
# Offline by default. CI also checks APT with network access and a stand-in executable.
set -euo pipefail
image=${1:-localhost/factorio:ubuntu}
network=none
updates=false
owner=0
expected=1234
case ${2:-} in
  --check-security) network=bridge; updates=true ;;
  --rootless) owner=1000; expected=1000 ;;
esac
docker run --rm --network "$network" --tmpfs "/factorio:exec,mode=755,uid=$owner,gid=$owner" \
  -e EXPECTED_ID="$expected" -e GAME_OWNER="$owner" \
  -e UPDATE_OS_ON_START="$updates" -e PUID=1234 -e PGID=1234 \
  -i --entrypoint /bin/bash "$image" -eu <<'TEST'
case "$(uname -m)" in
  x86_64) bin=x64 ;;
  aarch64) bin=arm64 ;;
  *) exit 1 ;;
esac
cd /factorio
mkdir -p "headless/bin/$bin" headless/data/base saves config
printf '%s\n' '{"version":"2.1.26"}' >headless/data/base/info.json
for file in map-settings map-gen-settings server-settings; do
  echo '{}' >"headless/data/$file.example.json"
done
printf '%s\n' '{"name":"preserved"}' >config/server-settings.json
touch saves/existing.zip
cat >"headless/bin/$bin/factorio" <<'STUB'
#!/bin/bash
set -euo pipefail
[[ $(id -u) == "$EXPECTED_ID" && $(id -g) == "$EXPECTED_ID" ]]
[[ $VERSION == 2.1.26 ]]
[[ $(stat -c %u /factorio/headless) == "$GAME_OWNER" ]]
[[ -w /factorio/saves && -s /factorio/config/rconpw ]]
[[ $(jq -r .name /factorio/config/server-settings.json) == preserved ]]
[[ $1 == --config ]]
grep -Fxq 'read-data=/factorio/headless/data' "$2"
grep -Fxq 'write-data=/factorio' "$2"
printf '%s\n' "$@" | grep -Fx -- '--start-server-load-latest'
echo "Mounted release and user ID OK"
STUB
chmod +x "headless/bin/$bin/factorio"
cd /
exec /docker-entrypoint.sh
TEST
