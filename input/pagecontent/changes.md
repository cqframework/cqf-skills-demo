### 0.1.0 (2026-12-03)

First version:

- The HbA1c monitoring recommendation (PlanDefinition), its activity (ActivityDefinition), the
  DiabetesHbA1cMonitoring and DemoCommon libraries, and the Diabetes and HbA1c Laboratory Test value
  sets.
- The [Adults With Diabetes: HbA1c Testing](measure.html) measure and its DiabetesHbA1cTesting
  library, which complement the recommendation, with tests on the same patients. The Measure
  claims the Quality Measure IG 2.0.0's computable proportion and CQL measure profiles.
- Seven synthetic test cases and the DiabetesHbA1cMonitoringTests test library.
- The generated [Library Reference](reference.html).
- Checks to run before pushing (QA errors and the Library Reference), and a continuous build on
  build.fhir.org.
