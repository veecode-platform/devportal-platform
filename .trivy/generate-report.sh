#!/usr/bin/env bash
# Generate a markdown vulnerability report from a Trivy JSON report.
# Usage: .trivy/generate-report.sh <report.json> <title>
# Output: markdown to stdout

set -euo pipefail

REPORT="${1:-}"
TITLE="${2:-Vulnerability Report}"

if [ -z "$REPORT" ]; then
  echo "Usage: $0 <report.json> <title>" >&2
  exit 1
fi

python3 -I - "$REPORT" "$TITLE" <<'PYEOF'
import sys, json

report_path = sys.argv[1]
title = sys.argv[2]

with open(report_path) as f:
    report = json.load(f)

counts = {"CRITICAL": 0, "HIGH": 0, "MEDIUM": 0, "LOW": 0, "UNKNOWN": 0}
all_vulns = []

for result in report.get("Results", []):
    for vuln in result.get("Vulnerabilities", []) or []:
        severity = vuln.get("Severity", "UNKNOWN").upper()
        counts[severity] = counts.get(severity, 0) + 1
        all_vulns.append({
            "id": vuln.get("VulnerabilityID", ""),
            "pkg": vuln.get("PkgName", ""),
            "severity": severity,
            "installed": vuln.get("InstalledVersion", ""),
            "fixed": vuln.get("FixedVersion", ""),
            "title": vuln.get("Title", ""),
            "target": result.get("Target", ""),
        })

print(f"# {title}\n")
print("## Summary\n")
print("| Severity | Count |")
print("| -------- | ----- |")
for sev in ["CRITICAL", "HIGH", "MEDIUM", "LOW"]:
    print(f"| {sev.capitalize()} | {counts.get(sev, 0)} |")

total = sum(counts.values())
print(f"\nTotal: {total} vulnerabilities\n")

for sev in ["CRITICAL", "HIGH", "MEDIUM", "LOW"]:
    sev_vulns = [v for v in all_vulns if v["severity"] == sev]
    if not sev_vulns:
        continue
    print(f"## {sev.capitalize()} Vulnerabilities\n")
    print("| CVE | Package | Installed | Fixed | Title |")
    print("| --- | ------- | --------- | ----- | ----- |")
    for v in sev_vulns:
        fixed = v["fixed"] or "—"
        title = v["title"][:60] + "..." if len(v["title"]) > 60 else v["title"]
        print(f"| {v['id']} | {v['pkg']} | {v['installed']} | {fixed} | {title} |")
    print()
PYEOF
