#!/usr/bin/env bash
# PlanDefinition/$apply of hba1c-monitoring for one test case, with clinical-reasoning (the engine
# behind $apply in HAPI FHIR), against the published Libraries in output/. Prints the CarePlan.
#
#   scripts/apply.sh <test case> [as-of]      for example: scripts/apply.sh due-old-hba1c 2026-12-01
#
# Without as-of, the logic evaluates as of Now(). Runs the plan-definition skill's $apply runner, so it
# needs Java 17+, Maven and a clone of cqframework/cqf-skills (CQF_SKILLS, default ../cqf-skills).
# Build the IG first: only the published Libraries carry their CQL inline, which the engine needs;
# input/resources has ig-loader- attachments instead.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
run="${CQF_SKILLS:-$root/../cqf-skills}/skills/plan-definition/scripts/apply/run.sh"
case_id="${1:?usage: scripts/apply.sh <test case> [as-of]}"
case_dir="$root/input/tests/Library/DiabetesHbA1cMonitoringTests/$case_id"

[[ -f "$run" ]] || { echo "Can't find the plan-definition skill's runner at $run; set CQF_SKILLS" >&2; exit 1; }
[[ -f "$root/output/Library-DiabetesHbA1cMonitoring.json" ]] || { echo "Build the IG first: output/ is missing" >&2; exit 1; }
[[ -d "$case_dir" ]] || { echo "No test case $case_id" >&2; exit 1; }

# A folder in IG layout with flat resources, value sets and one test case's data. The value sets go
# directly in input/vocabulary: the file repository picks one layout for the whole folder, and here
# it is flat.
s="$root/.apply/ig"
rm -rf "$s"; mkdir -p "$s/input/resources" "$s/input/tests" "$s/input/vocabulary"
for f in Library-DemoCommon Library-DiabetesHbA1cMonitoring PlanDefinition-hba1c-monitoring \
         ActivityDefinition-order-hba1c-test; do
  cp "$root/output/$f.json" "$s/input/resources/"
done
cp "$root"/input/vocabulary/valueset/*.json "$s/input/vocabulary/"
cp "$case_dir"/*.json "$s/input/tests/"

args=()
[[ -n "${2:-}" ]] && args=(-p "As Of=dateTime:$2")
bash "$run" "$s" plan hba1c-monitoring "Patient/$case_id" "${args[@]}"
