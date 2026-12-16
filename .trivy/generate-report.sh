#!/usr/bin/env bash
# Generate markdown report from a trivy JSON report
INPUT="$1"
LABEL="${2:-Scan Results}"
if [ -z "$INPUT" ]; then
  echo "Usage: $0 <report.json> [label]"
  exit 1
fi

echo "## $LABEL"
echo ""

# Count by severity
CRITICAL=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="CRITICAL")] | length' "$INPUT")
HIGH=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="HIGH")] | length' "$INPUT")
MEDIUM=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="MEDIUM")] | length' "$INPUT")
LOW=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="LOW")] | length' "$INPUT")

echo "| Severity | Count |"
echo "|----------|-------|"
echo "| Critical | $CRITICAL |"
echo "| High     | $HIGH |"
echo "| Medium   | $MEDIUM |"
echo "| Low      | $LOW |"
echo ""

# List fixable vulnerabilities
FIXABLE=$(jq '[.Results[]?.Vulnerabilities[]? | select(.FixedVersion != null and .FixedVersion != "")] | length' "$INPUT")
echo "**Fixable:** $FIXABLE vulnerabilities have fixes available"
echo ""

# High/Critical details
if [ "$((CRITICAL + HIGH))" -gt 0 ]; then
  echo "### Critical / High Vulnerabilities"
  echo ""
  echo "| CVE | Package | Severity | Installed | Fixed |"
  echo "|-----|---------|----------|-----------|-------|"
  jq -r '[.Results[]?.Vulnerabilities[]? | select(.Severity == "CRITICAL" or .Severity == "HIGH")] | sort_by(.Severity) | .[] | "| \(.VulnerabilityID) | \(.PkgName) | \(.Severity) | \(.InstalledVersion) | \(.FixedVersion // "N/A") |"' "$INPUT"
fi
