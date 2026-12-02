#!/usr/bin/env bash
# Split a Trivy JSON report into two files:
#   main-report.json   – vulnerabilities NOT in dynamic-plugins-root (actionable)
#   plugins-report.json – vulnerabilities IN  dynamic-plugins-root (upstream)
set -euo pipefail

REPORT="${1:?Usage: $0 <report.json>}"
DIR="$(dirname "$REPORT")"

jq '{
  SchemaVersion: .SchemaVersion,
  ArtifactName: .ArtifactName,
  ArtifactType: .ArtifactType,
  Metadata: .Metadata,
  Results: [
    .Results[]? |
    select(.Target | contains("dynamic-plugins-root") | not)
  ]
}' "$REPORT" > "$DIR/main-report.json"

jq '{
  SchemaVersion: .SchemaVersion,
  ArtifactName: .ArtifactName,
  ArtifactType: .ArtifactType,
  Metadata: .Metadata,
  Results: [
    .Results[]? |
    select(.Target | contains("dynamic-plugins-root"))
  ]
}' "$REPORT" > "$DIR/plugins-report.json"

echo "Split complete: main-report.json and plugins-report.json written to $DIR"
