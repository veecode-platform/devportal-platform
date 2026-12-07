#!/usr/bin/env bash
# Generate a markdown report from a Trivy JSON report.
# Usage: .trivy/generate-report.sh <report.json> <title>
set -euo pipefail

REPORT="${1:?Usage: generate-report.sh <report.json> <title>}"
TITLE="${2:-Security Report}"

echo "# $TITLE"
echo ""
echo "Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo ""

# Severity counts
echo "## Summary"
echo ""
echo "| Severity | Count |"
echo "| -------- | ----- |"
for sev in CRITICAL HIGH MEDIUM LOW UNKNOWN; do
  COUNT=$(jq --arg s "$sev" '[.Results[]?.Vulnerabilities[]? | select(.Severity == $s)] | length' "$REPORT")
  echo "| $sev | $COUNT |"
done
echo ""

echo "## Vulnerabilities"
echo ""

# List vulnerabilities grouped by severity
for sev in CRITICAL HIGH MEDIUM LOW; do
  VULNS=$(jq --arg s "$sev" '
    [.Results[]? | .Target as $t | .Vulnerabilities[]? |
      select(.Severity == $s) |
      {target: $t, id: .VulnerabilityID, pkg: .PkgName, installed: .InstalledVersion, fixed: (.FixedVersion // "none"), title: .Title}
    ]
  ' "$REPORT")
  COUNT=$(echo "$VULNS" | jq 'length')
  if [ "$COUNT" -gt 0 ]; then
    echo "### $sev ($COUNT)"
    echo ""
    echo "| ID | Package | Installed | Fixed | Title |"
    echo "| -- | ------- | --------- | ----- | ----- |"
    echo "$VULNS" | jq -r '.[] | "| \(.id) | \(.pkg) | \(.installed) | \(.fixed) | \(.title // "") |"'
    echo ""
  fi
done
