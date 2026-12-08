#!/usr/bin/env bash
# Split a Trivy JSON report into main DevPortal and dynamic plugins reports.
# Usage: .trivy/split-report.sh <report.json>
set -euo pipefail

REPORT="${1:?Usage: split-report.sh <report.json>}"
DIR="$(dirname "$REPORT")"

# Main report: exclude dynamic-plugins-root targets
jq '
  .Results = [
    .Results[]? |
    select(.Target | test("dynamic-plugins-root") | not)
  ]
' "$REPORT" > "$DIR/main-report.json"

# Plugins report: include only dynamic-plugins-root targets
jq '
  .Results = [
    .Results[]? |
    select(.Target | test("dynamic-plugins-root"))
  ]
' "$REPORT" > "$DIR/plugins-report.json"

echo "Split complete: main-report.json and plugins-report.json written to $DIR/"
