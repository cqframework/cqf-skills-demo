These are the CQL patterns the IG's libraries use. Each follows the Using CQL With FHIR IG
(the `cql-ig` skill) and the CQL specification (the `cql` skill).

### Library conventions

- `using FHIR version '4.0.1'` and `include FHIRHelpers version '4.0.1' called FHIRHelpers` in every
  library. The FHIR ModelInfo's implicit conversions call FHIRHelpers, so without it, comparing a
  FHIR element with a CQL value doesn't compile.
- Library names are alphanumeric and match the Library resource's `name` and the last segment of its
  `url`. Versions are `major.minor.patch`.
- Value sets are declared by canonical URL. Membership is tested with retrieves and `in`, one value
  set at a time.
- Every top-level definition's type maps to a FHIR type (Boolean, String, DateTime, a FHIR resource,
  a list of them, or an interval of DateTime). The publisher builds a Library's `parameter` list from
  these types; a Tuple, a choice or an `Interval<Integer>` result would make it skip the Library's
  ELM, parameters and data requirements, with only a log message.
- The libraries aren't namespaced. Using CQL With FHIR says a namespace SHOULD be used (2.4); this IG
  leaves it out to stay small. See [Maintaining This IG](maintenance.html).

### Condition status

DemoCommon's `isActive()` is true for a clinical status of active, recurrence or relapse, compared
with `~` against codes declared in DemoCommon. Its `isNotRefuted()` treats a missing verification
status as not refuted: `~` with a null operand is false, not null, so the `not (... or ...)` is true.

```cql
define "Active Diabetes":
  [Condition: "Diabetes"] C
    where C.isActive()
      and C.isNotRefuted()
```

FHIRCommon 2.0.0 (in Using CQL With FHIR) has similar functions, but this IG keeps its own in
DemoCommon, so that the same CQL runs in the publisher, the VS Code CQL extension and
clinical-reasoning without adding FHIRCommon to each.

### Observation status and timing

DemoCommon's `isResulted()` keeps final, amended and corrected Observations. `effectiveInterval()`
turns the `effective[x]` choice into an interval: a point for a dateTime or instant, the period for a
Period, and null otherwise. It narrows the choice with `is` and `as` before converting each type.

```cql
define "Has Recent HbA1c":
  exists ("Resulted HbA1c Tests" O
    where end of O.effectiveInterval() during "Lookback Period"
  )
```

### Most recent

DemoCommon's `mostRecent()` returns the Observation whose effective time ends latest. A `sort by`
clause sorts the *result* of a query, and can't name the query's alias, so the function returns a
tuple carrying the sort key, sorts on that element, and takes the last:

```cql
define fluent function mostRecent(observations List<FHIR.Observation>):
  Last(
    observations O
      return Tuple { observation: O, effectiveEnd: end of O.effectiveInterval() }
      sort by effectiveEnd
  ).observation
```

Ascending, null sorts first, so an Observation with no effective time is returned only if none has
one. The tuple is internal to the function, so no top-level definition has a Tuple type.

### Evaluation time

`"Evaluation DateTime"` is `Coalesce("As Of", Now())`. Supplying `"As Of"` makes results
reproducible: the test cases' dates give the same results on any day. Without it, `$apply` in
production uses the current date and time.

### What the publisher caught

The IG Publisher compiles every `.cql` file a Library claims with its own translator (4.9.0, which
may differ from your editor's). The first draft of these libraries had two errors it reported in
`qa.txt`:

| Message | Cause | Fix |
| --- | --- | --- |
| `DemoCommon: Syntax error at sort` | `(query) sort by x` applied `sort` to a parenthesized expression, which isn't a query | Put `sort by` in the query, after `return` |
| `Expected an expression of type 'Quantity', but found an expression of type 'System.Quantity'` | In a library that uses FHIR, an unqualified `Quantity` type means `FHIR.Quantity`, so `parameter "HbA1c Lookback" Quantity default 6 months` didn't match its default | Declare it `System.Quantity` |
{: .grid}
