/*
@description: Population criteria for the Adults With Diabetes: HbA1c Testing measure: the share of
adults with active diabetes who had a resulted HbA1c test during the measurement period. It
complements the HbA1c monitoring recommendation, which prompts the test the measure looks for.
*/
library DiabetesHbA1cTesting version '0.1.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.1' called FHIRHelpers
include DemoCommon version '0.1.0' called DC

valueset "Diabetes": 'http://fhir.org/guides/cqf/skills-demo/ValueSet/diabetes'
valueset "HbA1c Laboratory Test": 'http://fhir.org/guides/cqf/skills-demo/ValueSet/hba1c-laboratory-test'

/*
@description: The period the measure reports on. Defaults to calendar year 2026.
*/
parameter "Measurement Period" Interval<DateTime>
  default Interval[@2026-01-01T00:00:00.000, @2027-01-01T00:00:00.000)

context Patient

/*
@description: True if the patient is 18 or older at the start of the measurement period
*/
define "Is Adult":
  AgeInYearsAt(date from start of "Measurement Period") >= 18

/*
@description: Diabetes conditions that are clinically active, not refuted, and began before the
end of the measurement period (or have no recorded onset)
*/
define "Active Diabetes":
  [Condition: "Diabetes"] C
    where C.isActive()
      and C.isNotRefuted()
      and (C.onsetInterval() is null
        or start of C.onsetInterval() on or before end of "Measurement Period")

/*
@description: True if the patient has at least one diabetes condition in "Active Diabetes"
*/
define "Has Active Diabetes":
  exists "Active Diabetes"

/*
@description: HbA1c tests with a final, amended or corrected result, taken during the measurement
period
*/
define "HbA1c Tests During Measurement Period":
  [Observation: "HbA1c Laboratory Test"] O
    where O.isResulted()
      and end of O.effectiveInterval() during "Measurement Period"

/*
@description: Adults with active diabetes
*/
define "Initial Population":
  "Is Adult"
    and "Has Active Diabetes"

/*
@description: Everyone in the initial population
*/
define "Denominator":
  "Initial Population"

/*
@description: Patients in the denominator with a resulted HbA1c test during the measurement period
*/
define "Numerator":
  "Denominator"
    and exists "HbA1c Tests During Measurement Period"
