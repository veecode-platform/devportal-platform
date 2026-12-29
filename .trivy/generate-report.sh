#!/bin/bash
# Generate a markdown report from a trivy JSON report
INPUT="$1"
TITLE="${2:-Security Report}"

echo "# $TITLE"
echo ""
echo "## Summary"
echo ""

# Count by severity
CRITICAL=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="CRITICAL")] | length' "$INPUT")
HIGH=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="HIGH")] | length' "$INPUT")
MEDIUM=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="MEDIUM")] | length' "$INPUT")
LOW=$(jq '[.Results[]?.Vulnerabilities[]? | select(.Severity=="LOW")] | length' "$INPUT")

echo "| Severity | Count |"
echo "| -------- | ----- |"
echo "| Critical | $CRITICAL |"
echo "| High     | $HIGH |"
echo "| Medium   | $MEDIUM |"
echo "| Low      | $LOW |"
echo ""

echo "## Vulnerabilities"
echo ""
jq -r '.Results[]? | .Target as $t | .Vulnerabilities[]? | select(.FixedVersion != null and .FixedVersion != "") | "- **[\(.Severity)]** \(.VulnerabilityID) in `\(.PkgName)` (\(.InstalledVersion) → \(.FixedVersion)) — target: \($t)"' "$INPUT"
