### The measure

> The percentage of adults with active diabetes who had a resulted HbA1c test during the measurement
> period.

This is synthetic content for the demonstration, not a real quality measure.

The measure complements the [HbA1c Monitoring recommendation](recommendation.html). The
recommendation acts at the point of care: it prompts a clinician to order a test for a patient who is
due one. The measure looks back over a year: of the patients who should be tested, how many were.
They share their building blocks: the DemoCommon library, both value sets and the test patients.

| Artifact | Role |
| --- | --- |
| [Adults With Diabetes: HbA1c Testing](Measure-diabetes-hba1c-testing.html) | A proportion measure, scored `increase` |
| [DiabetesHbA1cTesting](Library-DiabetesHbA1cTesting.html) | The population criteria the Measure names |
| [DemoCommon](Library-DemoCommon.html) | Shared functions, the same ones the recommendation's logic uses |
| [Diabetes](ValueSet-diabetes.html), [HbA1c Laboratory Test](ValueSet-hba1c-laboratory-test.html) | The same value sets as the recommendation |
{: .grid}

### Populations

| Population | Definition | Meaning |
| --- | --- | --- |
| Initial Population | `"Initial Population"` | Adults (18 or older at the start of the measurement period) with active diabetes |
| Denominator | `"Denominator"` | Everyone in the initial population |
| Numerator | `"Numerator"` | Patients in the denominator with a final, amended or corrected HbA1c result during the measurement period |
{: .grid}

The measurement period is the parameter `"Measurement Period"`, which defaults to calendar year 2026.
"Active diabetes" means a Condition in the Diabetes value set whose clinical status is active,
recurrence or relapse, that isn't refuted or entered in error, and that began on or before the end of
the measurement period (or has no recorded onset). The onset check uses a new DemoCommon function,
`onsetInterval()`, written to match the existing `effectiveInterval()`.

```cql
define "Numerator":
  "Denominator"
    and exists "HbA1c Tests During Measurement Period"
```

### How the Measure is built

- It claims the CRMI 2.0.0 shareable and publishable Measure profiles, like the recommendation's
  PlanDefinition, and declares itself shareable, computable and publishable with
  `cqf-knowledgeCapability`.
- CRMI 2.0.0 has no computable Measure profile, so the Measure also claims two from the
  [Quality Measure IG](https://hl7.org/fhir/uv/cqm/2.0.0/) 2.0.0 (`hl7.fhir.uv.cqm`):
  `cqm-proportionmeasure`, a computable proportion measure, and `cqm-cqlmeasure`, a measure whose
  criteria are CQL. They need a population basis (the `cqm-populationBasis` extension, `boolean`
  here: each patient is in a population or not), `improvementNotation`, and a `linkId` extension on
  the group and each population. It doesn't claim `cqm-publishablemeasure`, which requires
  version-independent and version-specific identifiers, a short name and a contact, which a
  demonstration has no use for.
- Each population's `criteria` names a definition with `text/cql-identifier`, the same expression
  language the PlanDefinition uses.
- Its `library` canonical is unversioned, for the same reason as the PlanDefinition's: the publisher
  matches the canonical's last path segment
  (see [Maintaining This IG](maintenance.html#known-publisher-issues)).
- A `relatedArtifact` points to the recommendation it complements.

### Results for the test patients

The same seven test patients run against both the recommendation's logic and the measure's (see
[Testing](testing.html)). Each row is checked by the test library.

| Test case | Recommendation applies (as of 2026-12-01) | Initial Population and Denominator | Numerator |
| --- | --- | --- | --- |
| `due-no-hba1c` | Yes | Yes | No |
| `due-old-hba1c` | Yes | Yes | **Yes** |
| `recent-hba1c` | No | Yes | Yes |
| `preliminary-only` | Yes | Yes | No |
| `resolved-diabetes` | No | No | No |
| `no-diabetes` | No | No | No |
| `child-diabetes` | No | No | No |
{: .grid}

`due-old-hba1c` shows how the two differ. Its HbA1c test on 2026-03-10 meets the annual measure, but
by December it is more than six months old, so the recommendation proposes another. A patient the
recommendation prompts for isn't necessarily missing from the numerator. `preliminary-only` is a near
miss for the numerator: its only 2026 result is preliminary, and its final result is from 2025.
