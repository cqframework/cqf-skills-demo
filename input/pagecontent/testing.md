The logic is tested with synthetic patients and a CQL test library, following the `cql` skill's
testing guide. The same test cases work in the VS Code CQL extension and through the `cql-mcp` server.

### Test cases

Each test case is a folder named with the patient's id, under
`input/tests/Library/DiabetesHbA1cMonitoringTests/`, holding one resource per file, named
`<ResourceType>-<id>.json`. The patient's given name is the case label the test library reads.

| Case | Data | Recommendation applies? | Measure: denominator, numerator |
| --- | --- | --- | --- |
| `due-no-hba1c` | Active type 2 diabetes; a blood glucose test (a near miss: not HbA1c) | Yes | Yes, no |
| `due-old-hba1c` | Active diabetes; a final HbA1c on 2026-03-10 | Yes | Yes, yes |
| `recent-hba1c` | Active diabetes; final HbA1c tests on 2026-02-01 and 2026-09-15 | No | Yes, yes |
| `preliminary-only` | Active diabetes; a *preliminary* HbA1c on 2026-10-01 and a final one on 2025-11-01 | Yes | Yes, no |
| `resolved-diabetes` | Diabetes with clinical status resolved | No | No, no |
| `no-diabetes` | A patient and nothing else, so every retrieve is empty | No | No, no |
| `child-diabetes` | Active type 1 diabetes, born 2014 | No | No, no |
{: .grid}

The recommendation is evaluated `"As Of"` 2026-12-01, set in `input/tests/config.jsonc`. The measure
uses its default measurement period, calendar year 2026. The same patients serve both, so one set of
test data covers the recommendation and the [measure](measure.html).

### The test library

[DiabetesHbA1cMonitoringTests](Library-DiabetesHbA1cMonitoringTests.html) includes
DiabetesHbA1cMonitoring and the measure's DiabetesHbA1cTesting, and defines one Boolean per test, true
when the test passes (`TestInitialPopulation` and `TestNumerator` check the measure):

```cql
define TestRecommendationApplies:
  case "Case"
    when 'due-no-hba1c' then Logic."Recommendation Applies" is true
    // ... every case is listed ...
    else false
  end

define _Passed:
  TestCaseIsKnown
    and TestRecommendationApplies
    and TestHasActiveDiabetes
    and TestMostRecentHbA1cDate
    and TestRationale
    and TestInitialPopulation
    and TestNumerator
```

- Tests are combined with `and`, not `AllTrue`: `AllTrue` ignores nulls, so a test that evaluated to
  null would count as passing.
- Assertions use `is true`, `is false` and `is null`, never `= null`.
- `TestRecommendationApplies` ends `else false`, so every case must be listed; tests that apply to
  only some cases end `else true`. `TestCaseIsKnown` catches a misspelled label.
- Expected values are written independently of the logic: dates as literals, rationale text in full.

### Running the tests

| Where | How |
| --- | --- |
| VS Code | Open the repository folder, open `DiabetesHbA1cMonitoringTests.cql`, right-click → **Execute CQL**. Results go to `input/tests/results/`. Value sets come from `input/vocabulary/valueset`, which needs the `ig.ini` at the root. |
| Agent | With the `cql-mcp` plugin: *"Run the DiabetesHbA1cMonitoringTests suite and report any case where `_Passed` isn't true."* The agent calls `cql_test_run_suite` (suite root `input/tests/Library`, config `input/tests/config.jsonc`); `cql_test_diff` compares two runs. |
{: .grid}

Nothing runs the tests automatically: cql-mcp needs an MCP client such as the agent, and the FHIR
auto-builder only builds the IG. Run the suite before pushing a change to the CQL or the test cases.

**Where value sets must be depends on the rest of the folder.** The CQL language server (behind both
VS Code and cql-mcp) picks one layout for the whole folder from what it finds (observed, not traced in
its code). In this repository the test cases are in per-type folders (`input/tests/Library/...`), and
the language server finds the value sets only in `input/vocabulary/valueset/`: with them directly in
`input/vocabulary`, every case with a Condition failed in cql-mcp with *"Unable to locate ValueSet"*,
and passing another folder as the terminology location changed nothing (observed). clinical-reasoning's
file repository behaves the same way, so `scripts/apply.sh`, whose staging folder is flat, copies the
value sets up a level (see [What $apply returns](recommendation.html#what-apply-returns)).

All 7 cases pass in cql-mcp's `cql_test_run_suite`, with `_Passed` true for every case.

An `"As Of"` passed to the test library also reaches the logic library it includes: run with
`"As Of"` 2027-06-01, `recent-hba1c` fails, as it should.
