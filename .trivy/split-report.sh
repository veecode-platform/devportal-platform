#!/usr/bin/env bash
# Split a Trivy JSON report into main (devportal base) and dynamic plugins.
# Usage: .trivy/split-report.sh <report.json>
# Output: .trivyscan/main-report.json and .trivyscan/plugins-report.json

set -euo pipefail

REPORT="${1:-}"
if [ -z "$REPORT" ]; then
  echo "Usage: $0 <report.json>" >&2
  exit 1
fi

OUTPUT_DIR="$(dirname "$REPORT")"

# Dynamic plugins live under /app/dynamic-plugins-root/ inside the image
python3 -I - "$REPORT" "$OUTPUT_DIR" <<'PYEOF'
import sys, json

report_path = sys.argv[1]
output_dir = sys.argv[2]

with open(report_path) as f:
    report = json.load(f)

main_results = []
plugins_results = []

for result in report.get("Results", []):
    target = result.get("Target", "")
    if "dynamic-plugins-root" in target:
        plugins_results.append(result)
    else:
        main_results.append(result)

main_report = dict(report)
main_report["Results"] = main_results

plugins_report = dict(report)
plugins_report["Results"] = plugins_results

with open(f"{output_dir}/main-report.json", "w") as f:
    json.dump(main_report, f, indent=2)

with open(f"{output_dir}/plugins-report.json", "w") as f:
    json.dump(plugins_report, f, indent=2)

print(f"Main report: {len(main_results)} result(s)")
print(f"Plugins report: {len(plugins_results)} result(s)")
PYEOF
