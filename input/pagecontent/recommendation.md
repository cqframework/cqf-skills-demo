### The recommendation

> For an adult with active diabetes who has no resulted HbA1c test within the last six months,
> propose an HbA1c test.

This is synthetic content for the demonstration, not clinical guidance.

| Artifact | Role |
| --- | --- |
| [HbA1c Monitoring for Adults with Diabetes](PlanDefinition-hba1c-monitoring.html) | A CPG recommendation definition (`eca-rule`) with one action |
| [Order HbA1c Test](ActivityDefinition-order-hba1c-test.html) | The action's definition: a CPG service request activity that proposes the test |
| [DiabetesHbA1cMonitoring](Library-DiabetesHbA1cMonitoring.html) | The logic the action's condition and dynamic value name |
| [DemoCommon](Library-DemoCommon.html) | Shared functions the logic uses |
| [Diabetes](ValueSet-diabetes.html), [HbA1c Laboratory Test](ValueSet-hba1c-laboratory-test.html) | The value sets the logic retrieves with |
{: .grid}

### How the pieces connect

- The PlanDefinition's `library` names DiabetesHbA1cMonitoring. The action's applicability
  `condition` is the expression `"Recommendation Applies"` (`text/cql-identifier`).
- The action's `definitionCanonical` points to the ActivityDefinition, versioned (`|0.1.0`).
- A `dynamicValue` with path `action.description` sets the description of the proposed action
  (the RequestGroup action) to `"Recommendation Rationale"`. A path without the `action.` prefix
  would set an element of the proposed ServiceRequest instead.
- The ActivityDefinition's `code` holds two codings: the CPG activity type `order-service`, which
  `cpg-servicerequestactivity` requires as a pattern, and LOINC `4548-4` for the test.

The PlanDefinition's `library` canonical is **not** versioned. The publisher finds the library for a
PlanDefinition by the last path segment of its canonical, and a `|0.1.0` suffix would be part of that
segment, so it would compute no effective data requirements
(see [Maintaining This IG](maintenance.html#known-publisher-issues)). Since the IG publishes only one
version of each Library, the unversioned canonical resolves to exactly one resource.

### The logic

```cql
define "Recommendation Applies":
  "Is Adult"
    and "Has Active Diabetes"
    and not "Has Recent HbA1c"
```

- `"Is Adult"`: 18 or older at the evaluation point.
- `"Has Active Diabetes"`: a Condition in the Diabetes value set whose clinical status is active,
  recurrence or relapse, and that isn't refuted or entered in error.
- `"Has Recent HbA1c"`: a final, amended or corrected HbA1c Observation whose effective time ends
  within `"Lookback Period"`.

Two parameters control it: `"As Of"`, the evaluation point (the current date and time if not
supplied), and `"HbA1c Lookback"` (default `6 months`). The patterns behind these definitions are on
[Authoring Patterns](patterns.html).

### What $apply returns

Results of `scripts/apply.sh <test case> 2026-12-01`, which runs PlanDefinition `$apply` with
clinical-reasoning 4.16.0 on the published resources, through the `plan-definition` skill's runner
(`run.sh … -p "As Of=dateTime:2026-12-01"`). The runner filters value set retrieves in memory: the file
repository can't search by value set, and with the default settings every retrieve such as
`[Condition: "Diabetes"]` fails with *"Only the NOT modifier is supported on tokens at this time"*.
This IG found that, and the fix moved into the skill.

| Test case | Result |
| --- | --- |
| `due-old-hba1c` | A CarePlan with a RequestGroup whose action has the description *"Patient has active diabetes and the most recent resulted HbA1c test (2026-03-10) is older than 6 months."* and a contained ServiceRequest with both codings, `intent` `proposal` and `status` `active` |
| `due-no-hba1c` | The same, with the description *"Patient has active diabetes and no resulted HbA1c test on record."* |
| `recent-hba1c` | A CarePlan whose RequestGroup has no action |
{: .grid}

Two behaviours the `plan-definition` skill documents are visible here, and one it doesn't list:

- The ServiceRequest's `status` is `active`, not `draft`: clinical-reasoning's default.
- The ActivityDefinition's `priority` (`routine`) isn't copied to the ServiceRequest. The skill notes
  that many elements come out empty unless dynamicValues fill them; it doesn't name `priority`.
- When the condition fails at run time, the action is kept with **no** ServiceRequest, and the error
  is only in a `cqf-messages` OperationOutcome. That is what the first run showed, before the runner
  filtered value sets in memory (see [Testing](testing.html#running-the-tests)). Always check the
  RequestGroup for actions with no `resource`.
