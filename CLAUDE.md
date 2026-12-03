# CQF Skills Demo Content IG

A small, synthetic FHIR R4 content IG (an HbA1c monitoring recommendation, a complementary HbA1c
testing measure, their CQL, value sets and test cases) that demonstrates the cqf-skills plugins. `.claude/settings.json` declares them,
but they must be installed per clone (`claude plugin install <name>@cqf-skills --scope project`;
see README). If a skill below isn't available, say so rather than answering from memory.

## Use the skills

Load the matching skill before answering or editing; its pinned, cited guidance beats memory.

| Task | Skill |
| --- | --- |
| `ig.ini`, the ImplementationGuide resource, building, `qa.txt`, `ignoreWarnings.txt` | `ig-publisher` |
| Any `.cql` file | `cql`, and `cql-ig` for FHIR-specific rules and Library packaging |
| Test cases in `input/tests`, `config.jsonc`, Execute CQL | `vscode-cql`; running suites from the agent: `cql-mcp` (`cql_test_run_suite` with suiteRoot `input/tests/Library`, suiteName `DiabetesHbA1cMonitoringTests`, configPath `input/tests/config.jsonc`) |
| Which profile an artifact claims, `cqf-` extensions | `crmi`, `cpg` |
| The PlanDefinition, ActivityDefinition and `$apply` | `plan-definition` |
| `input/pagecontent/reference.md` | `library-reference` |
| FHIR resource structure, test data | `fhir` |

## Conventions

- **No FSH.** Every resource is hand-written JSON: the IG resource is `input/cqf-skills-demo.json`,
  artifacts are in `input/resources`, the test library's Library is in `input/examples`, and value sets
  are in `input/vocabulary/valueset` (the language server, and so cql-mcp and VS Code, finds them only
  there for this project's layout; `scripts/apply.sh` flattens them into its own staging folder).
- Each Library's content is only `{"id": "ig-loader-<Name>.cql", "contentType": "text/cql"}`; the
  publisher fills in CQL, ELM, parameters, data requirements and dependencies. Don't add them by hand.
- Top-level CQL definitions must have types the publisher maps to FHIR (no Tuple, choice or
  `Interval<Integer>` results), or the Library silently gets no ELM.
- In CQL that uses FHIR, write `System.Quantity` (a bare `Quantity` means `FHIR.Quantity`).
- Canonicals are under `http://fhir.org/guides/cqf/skills-demo`. Never use a canonical containing
  "example": the publisher then skips effective data requirements without a message.
- The PlanDefinition's `library` canonical stays unversioned (the publisher matches the last path
  segment); `definitionCanonical` is versioned.
- Test cases: `input/tests/Library/DiabetesHbA1cMonitoringTests/<patient id>/<Type>-<id>.json`, one
  resource per file, patient given name = case id. Add new cases to the test library's `case`
  expressions and `"Known Cases"`.
- `input/pagecontent/reference.md` is generated: never edit it by hand.
- All data is synthetic. No PHI.

## Commands

```sh
java -jar input-cache/publisher.jar -ig . -tx n/a      # build (download 3.0.9 into input-cache first)
python scripts/check_qa.py                              # QA errors other than the known ones
scripts/apply.sh due-old-hba1c 2026-12-01              # PlanDefinition/$apply for one case (needs CQF_SKILLS or ../cqf-skills)
python scripts/gen_library_reference.py scripts/reference-config.json --root .   # regenerate the reference (--check to verify)
```

After changing CQL or the pages that discuss it: run the tests with cql-mcp (nothing runs them automatically), regenerate the reference, rebuild and
run `check_qa.py`. Known publisher issues are on `input/pagecontent/maintenance.md`, and the one known
QA error (reported for the PlanDefinition and the Measure) is in `scripts/known-qa-errors.txt`.

Don't commit build outputs (`output/`, `temp/`, `template/`, `input-cache/publisher.jar`,
`Requirements-fromNarrative.json`) or scripts in the repository root (a QA error from IG Publisher
3.0.6). Do commit `input/oids.ini`.
