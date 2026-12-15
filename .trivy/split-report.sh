#!/usr/bin/env bash
# Split trivy JSON report into main (devportal base) and plugins (dynamic-plugins-root)
INPUT="$1"
if [ -z "$INPUT" ]; then
  echo "Usage: $0 <report.json>"
  exit 1
fi
DIR="$(dirname "$INPUT")"

jq '{SchemaVersion: .SchemaVersion, ArtifactName: .ArtifactName, ArtifactType: .ArtifactType, Metadata: .Metadata, Results: [.Results[]? | select(.Target | test("dynamic-plugins-root") | not)]}' "$INPUT" > "$DIR/main-report.json"
jq '{SchemaVersion: .SchemaVersion, ArtifactName: .ArtifactName, ArtifactType: .ArtifactType, Metadata: .Metadata, Results: [.Results[]? | select(.Target | test("dynamic-plugins-root"))]}' "$INPUT" > "$DIR/plugins-report.json"
echo "Split complete: main-report.json and plugins-report.json"
