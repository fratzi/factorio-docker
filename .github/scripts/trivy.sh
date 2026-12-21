#!/usr/bin/env bash
# Scan local build candidates or public registry images. Never run the target.
set -euo pipefail
source_type=${1:?Expected docker or remote}
shift
[[ $source_type == docker || $source_type == remote ]] || exit 2
(( $# > 0 )) || exit 2
arch=$(dpkg --print-architecture)
version=0.77.0
case "$arch" in
  amd64) asset=64bit; sha=c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6 ;;
  arm64) asset=ARM64; sha=fd74c0251b136a68532f1cdbe38c3a52c2da1b4f11b0b81f643babfbc36ca595 ;;
  *) exit 2 ;;
esac
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
curl -fsSL --retry 3 "https://github.com/aquasecurity/trivy/releases/download/v$version/trivy_${version}_Linux-$asset.tar.gz" -o "$work/trivy.tar.gz"
echo "$sha  $work/trivy.tar.gz" | sha256sum --check
tar -xzf "$work/trivy.tar.gz" -C "$work" trivy
report="$work/report.json"
policy="$(dirname "$0")/trivy-policy.jq"
summary=${GITHUB_STEP_SUMMARY:-/dev/stdout}
{
  echo "### Trivy $version · linux/$arch"
  echo '| Image | Low | Medium | High | Critical without fix | Critical with fix |'
  echo '|---|---:|---:|---:|---:|---:|'
} >> "$summary"

failed=0
for image in "$@"; do
  echo "Scanning $image on linux/$arch"
  if ! "$work/trivy" image --scanners vuln --image-src "$source_type" --platform "linux/$arch" \
      --cache-dir "$work/cache" --no-progress --timeout 5m --list-all-pkgs \
      --format json --output "$report" "$image" ||
      ! jq -e --arg arch "$arch" '
        .Metadata.ImageConfig.architecture == $arch and .Metadata.OS.Family == "ubuntu"
        and any(.Results[]; .Class == "os-pkgs" and (.Packages | length) > 0)
      ' "$report" >/dev/null; then
    echo "::error::Failed to scan Ubuntu packages in $image on $arch"
    echo "| $image | Scan failed | — | — | — | — |" >> "$summary"
    failed=1
    continue
  fi

  counts=$(jq -er -f "$policy" "$report")
  IFS=$'\t' read -r low medium high unresolved fixable <<< "$counts"
  echo "| $image | $low | $medium | $high | $unresolved | $fixable |" >> "$summary"
  echo 'Severity / ID / target / package / installed / fixed in'
  jq -r '.Results[] | .Target as $target | .Vulnerabilities[]? |
    [.Severity, .VulnerabilityID, $target, .PkgName, .InstalledVersion, (.FixedVersion // "-")] | @tsv' "$report"
  if (( high + unresolved > 0 )); then
    echo "::warning::$image ($arch) has $high HIGH findings and $unresolved unfixed CRITICAL findings. Review the log."
  fi
  if (( fixable > 0 )); then
    echo "::error::$image ($arch) has $fixable CRITICAL findings with available fixes."
    failed=1
  fi
done
exit "$failed"
