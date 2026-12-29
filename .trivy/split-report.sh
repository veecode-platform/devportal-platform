#!/bin/bash
# Split trivy report into main (devportal base) and plugins (dynamic plugins)
INPUT="$1"
OUTDIR="$(dirname "$INPUT")"

# Main report: exclude dynamic-plugins-root paths
jq '{SchemaVersion: .SchemaVersion, ArtifactName: .ArtifactName, ArtifactType: .ArtifactType, Metadata: .Metadata, Results: [.Results[]? | select(.Target | test("dynamic-plugins-root") | not)]}' "$INPUT" > "$OUTDIR/main-report.json"

# Plugins report: only dynamic-plugins-root paths
jq '{SchemaVersion: .SchemaVersion, ArtifactName: .ArtifactName, ArtifactType: .ArtifactType, Metadata: .Metadata, Results: [.Results[]? | select(.Target | test("dynamic-plugins-root"))]}' "$INPUT" > "$OUTDIR/plugins-report.json"
