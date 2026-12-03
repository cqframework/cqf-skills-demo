### Introduction

This implementation guide is a **demonstration**. It publishes one small piece of computable clinical
knowledge, a recommendation to order a hemoglobin A1c (HbA1c) test for adults with diabetes who
haven't had one recently, together with everything a real content IG carries: shared and
artifact-specific CQL libraries, value sets, a CPG recommendation definition, an activity
definition, synthetic test cases, a CQL test library and a generated library reference.

Its purpose is to show how the [cqf-skills](https://github.com/cqframework/cqf-skills) plugins help
an author, with an AI agent, **develop** content like this and **keep it correct** as the IG, its
dependencies and its tooling change. Each page says which skill helped with which file, and the
[Skills Walkthrough](skills.html) gives prompts you can try against this repository. New to all this? Start with [Getting Started](getting-started.html).

> **Note:** All content in this IG is synthetic and for demonstration only. The value sets are small
> hand-picked code lists, not curated clinical value sets, and the recommendation is not clinical
> guidance.

### What's in this IG

| Artifact | Kind | Built with skills |
| --- | --- | --- |
| [HbA1c Monitoring for Adults with Diabetes](PlanDefinition-hba1c-monitoring.html) | CPG recommendation definition (PlanDefinition) | `cpg`, `crmi`, `plan-definition` |
| [Order HbA1c Test](ActivityDefinition-order-hba1c-test.html) | CPG service request activity (ActivityDefinition) | `cpg`, `crmi`, `plan-definition` |
| [Adults With Diabetes: HbA1c Testing](Measure-diabetes-hba1c-testing.html) | Proportion measure (Measure) | `crmi`, `cql-ig` |
| [DiabetesHbA1cMonitoring](Library-DiabetesHbA1cMonitoring.html) | Logic library | `cql`, `cql-ig`, `crmi` |
| [DiabetesHbA1cTesting](Library-DiabetesHbA1cTesting.html) | Measure logic library | `cql`, `cql-ig`, `crmi` |
| [DemoCommon](Library-DemoCommon.html) | Shared library | `cql`, `cql-ig` |
| [DiabetesHbA1cMonitoringTests](Library-DiabetesHbA1cMonitoringTests.html) | CQL test library | `cql`, `vscode-cql`, `cql-mcp` |
| [Diabetes](ValueSet-diabetes.html), [HbA1c Laboratory Test](ValueSet-hba1c-laboratory-test.html) | Value sets | `crmi`, `vscode-cql` |
| [Library Reference](reference.html) | Generated page | `library-reference` |
| The build itself (`ig.ini`, the ImplementationGuide resource, `ignoreWarnings.txt`) | Configuration | `ig-publisher` |
{: .grid}

### Pages

- [Developing This IG With CQF Skills](skills.html): which plugin does what, and prompts to try.
- [HbA1c Monitoring Recommendation](recommendation.html): how the recommendation, its activity and
  its logic fit together, and what `$apply` returns.
- [HbA1c Testing Measure](measure.html): a proportion measure that complements the recommendation,
  and how its results compare for the test patients.
- [Authoring Patterns](patterns.html): the CQL patterns the libraries use.
- [Testing](testing.html): the test cases and the test library, and how to run them.
- [Library Reference](reference.html): every library and public declaration, generated.
- [Maintaining This IG](maintenance.html): the checks to run when something changes.
- [Change Log](changes.html).

### Dependencies

| Package | Version | Used for |
| --- | --- | --- |
| `hl7.fhir.uv.cql` | 2.0.0 | The CQLLibrary profile, FHIRHelpers and the FHIR ModelInfo |
| `hl7.fhir.uv.crmi` | 2.0.0 | Shareable, publishable and computable artifact profiles |
| `hl7.fhir.uv.cpg` | 2.0.0 | Recommendation and service request activity profiles |
| `hl7.fhir.uv.cqm` | 2.0.0 | Computable proportion and CQL measure profiles (the Quality Measure IG) |
{: .grid}

The IG is built with IG Publisher 3.0.9 and `cqf.fhir.template#2.0.0`.

{% include dependency-table.xhtml %}

### Cross-version analysis

{% include cross-version-analysis.xhtml %}

### Global profiles

{% include globals-table.xhtml %}

### Intellectual property

{% include ip-statements.xhtml %}
