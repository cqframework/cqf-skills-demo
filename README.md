# CQF Skills Demo Content IG

A small FHIR content implementation guide, built to show how the
[cqf-skills](https://github.com/cqframework/cqf-skills) plugins help develop and maintain content
IGs with an AI agent such as Claude Code.

The IG publishes one piece of synthetic computable knowledge: a recommendation to order an HbA1c
test for adults with active diabetes and no recent result. It has everything a real content IG
carries:

- a CPG recommendation **PlanDefinition** and service request **ActivityDefinition**, profiled with
  CRMI and CPG 2.0.0;
- a **Measure** (a proportion measure of HbA1c testing) that complements the recommendation;
- three **CQL libraries** (shared functions, the recommendation's logic and the measure's
  population criteria) packaged as FHIR Libraries that the IG Publisher compiles;
- two **value sets**;
- seven synthetic **test cases** and a **CQL test library**;
- a generated **Library Reference** page;
- **checks** to run before pushing: QA errors and whether the reference page is current;
- a **continuous build** on build.fhir.org, at <https://build.fhir.org/ig/cqframework/cqf-skills-demo/>.

All resources are hand-written JSON (no FSH). All content is synthetic and for demonstration only.

## Getting started

1. Install the cqf-skills plugins for this project. `.claude/settings.json` declares the
   marketplace and lists the plugins this IG uses, but Claude Code doesn't install plugins that only
   a shared project settings file enables: each person installs them once per clone. In a session in
   this folder, use `/plugin` (`/plugins` in VS Code) and choose "Install for this project", or from a
   shell with the `claude` CLI:

   ```sh
   claude plugin marketplace add cqframework/cqf-skills     # if it isn't already known
   for p in cql cql-mcp fhir clinical-reasoning fhir-ig; do
     claude plugin install "$p@cqf-skills" --scope project
   done
   ```

   Then run `/reload-plugins` or start a new session, and check the `/plugin` Installed tab.

2. Build the IG (Java 17+, Jekyll):

   ```sh
   mkdir -p input-cache
   curl -sSfL -o input-cache/publisher.jar \
     https://github.com/HL7/fhir-ig-publisher/releases/download/3.0.9/publisher.jar
   java -jar input-cache/publisher.jar -ig .
   python scripts/check_qa.py
   ```

   Open `output/index.html`. The pages explain the IG, and [Developing This IG With CQF
   Skills](input/pagecontent/skills.md) walks through which skill did what.

3. Run the CQL tests with cql-mcp: ask the agent *"Run the DiabetesHbA1cMonitoringTests suite"*,
   or in VS Code right-click `DiabetesHbA1cMonitoringTests.cql` → Execute CQL.

4. Run `$apply` for a test case (Java 17+, Maven, and a clone of cqf-skills at `../cqf-skills` or in
   `CQF_SKILLS`; it runs the `plan-definition` skill's runner):

   ```sh
   scripts/apply.sh due-old-hba1c 2026-12-01
   ```

## Try it

Prompts to give the agent in this repository, and the skills they exercise:

| Prompt | Skills |
| --- | --- |
| "Add a definition for patients whose most recent HbA1c is above 9%, with test cases, and update the reference page." | `cql`, `cql-ig`, `vscode-cql`, `library-reference` |
| "Review DiabetesHbA1cMonitoring against the Using CQL With FHIR conformance requirements." | `cql-ig` |
| "Does the PlanDefinition conform to everything CPG 2.0.0 and CRMI 2.0.0 require of the profiles it claims?" | `cpg`, `crmi` |
| "What will $apply return for the preliminary-only case, and why?" | `plan-definition` |
| "Build the IG and explain every warning in qa.txt." | `ig-publisher` |
| "IG Publisher has a new release. What could change for this IG?" | `ig-publisher` |
| "Run the test suite with cql-mcp and debug any failing case." | `cql-mcp`, `cql` |

## What building it found

Building this IG with the skills turned up problems worth knowing about, each recorded with its
evidence on the [maintenance page](input/pagecontent/maintenance.md):

- The IG Publisher (3.0.9) silently skips effective data requirements for any library canonical
  containing "example", and doesn't match a versioned library canonical.
- For an IG depending on Using CQL With FHIR 2.0.0, it writes an unresolvable FHIRHelpers canonical
  into the effective data requirements: a QA error, on the PlanDefinition and the Measure, that the
  IG can't fix.
- clinical-reasoning's file repository can't search by value set, so value set retrieves need
  in-memory filtering (now in the `plan-definition` skill's runner), and both it and the CQL language server pick one folder layout for the whole project, so where
  value sets must go depends on how the test cases are laid out.
- The publisher's CQL translator caught a `sort by` on a non-query and a bare `Quantity` that means
  `FHIR.Quantity`.

## Layout

```text
ig.ini                              names the IG resource and pins cqf.fhir.template#2.0.0
input/cqf-skills-demo.json          the ImplementationGuide resource (pages, dependencies, parameters)
input/cql/                          CQL libraries and cql-options.json (path-binary)
input/resources/                    Libraries, PlanDefinition, ActivityDefinition, Measure
input/examples/                     the test library's Library
input/vocabulary/valueset/          value sets, with precomputed expansions
input/tests/                        test cases and config.jsonc (VS Code CQL extension layout)
input/pagecontent/                  pages; reference.md is generated
input/includes/menu.xml             the site menu
input/ignoreWarnings.txt            suppressed QA messages, each with a reason
input/oids.ini                      OIDs the publisher assigned (from auto-oid-root)
scripts/check_qa.py                 fails on QA errors not in known-qa-errors.txt
scripts/apply.sh                    $apply for one test case, through the plan-definition skill
scripts/gen_library_reference.py    copied from the library-reference skill
.claude/settings.json               declares the cqf-skills marketplace and the plugins to install
```

## License

[CC0 1.0 Universal](LICENSE). HL7®, FHIR® and the FHIR flame logo are registered trademarks of
Health Level Seven International.
