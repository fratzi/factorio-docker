# Keep the release decision independent of log formatting.
[.Results[].Vulnerabilities[]?] as $all
| [$all[] | select(.Severity == "CRITICAL")] as $critical
| [
    ([$all[] | select(.Severity == "LOW")] | length),
    ([$all[] | select(.Severity == "MEDIUM")] | length),
    ([$all[] | select(.Severity == "HIGH")] | length),
    ([$critical[] | select((.FixedVersion // "") == "")] | length),
    ([$critical[] | select((.FixedVersion // "") != "")] | length)
  ]
| @tsv
