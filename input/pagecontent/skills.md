This page explains how the [cqf-skills](https://github.com/cqframework/cqf-skills) plugins were used
to build this IG, and how to use them to change it. Each skill is a folder of instructions,
references and scripts that an agent such as Claude Code loads when a task needs it. The skills
ground their answers in pinned versions of the specifications and tools, and cite them.

### Setting up

This repository's `.claude/settings.json` declares the cqf-skills marketplace and lists the plugins
the IG uses. Claude Code doesn't install plugins that only a shared project settings file enables, so
each person installs them once per clone, for this project:

```sh
claude plugin marketplace add cqframework/cqf-skills     # if it isn't already known
claude plugin install cql@cqf-skills --scope project
claude plugin install cql-mcp@cqf-skills --scope project
claude plugin install fhir@cqf-skills --scope project
claude plugin install clinical-reasoning@cqf-skills --scope project
claude plugin install fhir-ig@cqf-skills --scope project
```

In a session, `/plugin` (`/plugins` in the VS Code extension) does the same: choose "Install for this
project" for each. Then reload with `/reload-plugins` or start a new session.

Several skills read a local knowledge base built from the published packages. Build each one once,
from the skill's folder: `bash scripts/build-kb.sh` for `crmi`, `cpg`, `cql-ig` and
`fhir-extensions`.

`scripts/apply.sh` runs the `plan-definition` skill's `$apply` runner, so it also needs a clone of
cqf-skills (`CQF_SKILLS`, by default `../cqf-skills`).

### Which plugin does what here

| Plugin | Skill | What it did for this IG |
| --- | --- | --- |
| `fhir-ig` | `ig-publisher` | `ig.ini`, the ImplementationGuide resource and its `path-binary` parameter, the template pin, `ignoreWarnings.txt`, reading `qa.txt`, and tracing three problems to the publisher's source (see [Maintaining This IG](maintenance.html#known-publisher-issues)) |
| `cql` | `cql` | The CQL language, the test library method (Boolean tests combined with `and` in `_Passed`), sorting in queries |
| `cql` | `cql-ig` | Library naming, FHIRHelpers, the CQLLibrary profile, packaging CQL in a Library, types the publisher can map |
| `cql` | `vscode-cql` | The `input/tests` layout, file names, `config.jsonc` and its `As Of` parameter, and why value sets carry an `expansion` |
| `cql` | `library-reference` | The generated [Library Reference](reference.html) and its `--check` in CI |
| `cql-mcp` | `cql-mcp` | Running the test suite from the agent, and comparing runs |
| `clinical-reasoning` | `crmi` | Which shareable, publishable and computable profiles each artifact claims, and what each requires |
| `clinical-reasoning` | `cpg` | The recommendation definition and service request activity profiles, and the activity type pattern |
| `clinical-reasoning` | `plan-definition` | Actions, applicability conditions, `dynamicValue` paths, `$apply` and its gotchas, and the `$apply` runner `scripts/apply.sh` calls |
| `fhir` | `fhir` | R4 element tables, terminology system URIs, references in test data |
{: .grid}

Skills this IG doesn't use: `fsh` (this IG authors its resources as JSON), `uscore`,
`usqualitycore`, `us-cql-ig`, `cms-qmd` and `madie` (it is not a US or CMS measure IG),
`questionnaire`, `modelinfo-docs` (it uses FHIR directly, with no model info of its own),
`fhir-extensions` (it uses only the `cqf-knowledgeCapability` extension, which `crmi` covers) and
`trusted-ig-template` (it uses the CQF template unchanged).

### How the IG was built, step by step

Each step names the skill that guided it and what came out of it. The prompts are examples to try
against this repository.

1. **Lay out the IG.** *"Set up a content IG for a CDS recommendation, with CQL in input/cql, on
   cqf.fhir.template 2.0.0."* `ig-publisher` gave the folder layout, noted that `ig.ini` must start
   with `[IG]`, and that **no layer has a default for `path-binary`**, so the IG sets it. It also
   warned that a committed `_genonce.sh` in the root is a QA error from 3.0.6, so the build scripts
   live in `scripts/`.
2. **Choose profiles.** *"Which CRMI and CPG profiles should a recommendation PlanDefinition and its
   ActivityDefinition claim, and what do they require?"* `crmi` and `cpg` read their knowledge bases:
   the CRMI capability profiles are claimed together (each derives from the base resource), the
   publishable ones need `date`, `cpg-recommendationdefinition` fixes `type` to `eca-rule`, and
   `cpg-servicerequestactivity` needs the `order-service` activity type as a pattern on `code`.
3. **Write the logic.** *"Write a CQL library that decides whether an adult with diabetes is due an
   HbA1c test."* `cql` and `cql-ig` set the conventions: `using FHIR version '4.0.1'`, FHIRHelpers
   included with a `called` alias, value sets by canonical URL, descriptive Initial Case names, and
   top-level definitions whose types the publisher can map to FHIR (a Tuple or a choice would stop
   it producing ELM, parameters and data requirements, with only a log message).
4. **Package it.** `cql-ig` and `ig-publisher`: each Library has a `content` attachment with
   `id: ig-loader-<file>.cql`, and the publisher fills in the CQL, ELM, parameters, data requirements
   and dependencies. The publisher's translator (4.9.0) found two real errors in the first draft;
   see [Authoring Patterns](patterns.html#what-the-publisher-caught).
5. **Define the recommendation.** *"Write the PlanDefinition and ActivityDefinition, and tell me what
   $apply will return."* `plan-definition` explained that only `applicability` conditions decide
   whether an action applies, that a `dynamicValue` path starting `action.` sets the RequestGroup
   action rather than the proposed request, and that a condition that fails at run time keeps the
   action but drops its proposed request. We saw that happen; see
   [the recommendation page](recommendation.html#what-apply-returns).
6. **Test.** *"Write test cases and a test library for the logic."* `cql` gave the method (one
   Boolean per test, `case` on the case label, `else false` where every case must be listed, a
   near-miss in each case and one case with no data), and `vscode-cql` the layout
   (`input/tests/Library/<Lib>/<patient id>/<Type>-<id>.json`, one resource per file). See
   [Testing](testing.html).
7. **Document.** *"Generate a library reference page."* `library-reference` wrote the configuration
   and the page, and listed undocumented declarations.
8. **Build and read QA.** *"Build the IG and explain every error and warning in qa.txt."*
   `ig-publisher` separated messages to fix from those to suppress, and the three publisher problems
   from both.

### Prompts for maintaining the IG

- *"Add a definition for patients whose last HbA1c was above 9%, with tests."* (`cql`, `cql-ig`,
  `vscode-cql`; then regenerate the reference with `library-reference`.)
- *"IG Publisher 3.1.0 is out. What changes for this IG?"* (`ig-publisher` compares its pinned
  citations with the new release.)
- *"Review DiabetesHbA1cMonitoring against the Using CQL With FHIR conformance requirements."*
  (`cql-ig` cites them by number.)
- *"Does the PlanDefinition still conform to CPG 2.0.0 and CRMI 2.0.0?"* (`cpg`, `crmi`.)
- *"Why does $apply return no ServiceRequest for due-no-hba1c?"* (`plan-definition`; run
  `scripts/apply.sh due-no-hba1c 2026-12-01`.)
- *"Explain this QA warning, and whether it is safe to suppress."* (`ig-publisher`.)
