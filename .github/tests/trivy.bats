#!/usr/bin/env bats

@test "Trivy separates warnings from critical findings with a fix across all targets" {
  run jq -er -f "$BATS_TEST_DIRNAME/../scripts/trivy-policy.jq" <<'JSON'
{"Results":[
  {"Vulnerabilities":[{"Severity":"LOW"},{"Severity":"MEDIUM"},{"Severity":"HIGH","FixedVersion":"1.1"}]},
  {"Vulnerabilities":[{"Severity":"CRITICAL"},{"Severity":"CRITICAL","FixedVersion":""}]},
  {"Vulnerabilities":[{"Severity":"CRITICAL","FixedVersion":"2.2"}]},
  {"Class":"os-pkgs"}
]}
JSON
  [ "$status" -eq 0 ]
  [ "$output" = $'1\t1\t1\t2\t1' ]
}

@test "Trivy accepts an image with no reported vulnerabilities" {
  run jq -er -f "$BATS_TEST_DIRNAME/../scripts/trivy-policy.jq" <<< '{"Results":[{"Class":"os-pkgs"}]}'
  [ "$status" -eq 0 ]
  [ "$output" = $'0\t0\t0\t0\t0' ]
}
