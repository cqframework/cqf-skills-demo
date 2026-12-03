/*
@description: Decision logic for the HbA1c monitoring recommendation: an adult with active diabetes
and no resulted HbA1c test within the lookback period should have one ordered.
*/
library DiabetesHbA1cMonitoring version '0.1.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.1' called FHIRHelpers
include DemoCommon version '0.1.0' called DC

valueset "Diabetes": 'http://fhir.org/guides/cqf/skills-demo/ValueSet/diabetes'
valueset "HbA1c Laboratory Test": 'http://fhir.org/guides/cqf/skills-demo/ValueSet/hba1c-laboratory-test'

/*
@description: The point in time the recommendation is evaluated at. When not supplied, the
evaluation uses the current date and time.
*/
parameter "As Of" DateTime

/*
@description: How long a resulted HbA1c test counts as recent
*/
parameter "HbA1c Lookback" System.Quantity default 6 months

context Patient

/*
@description: The evaluation point: "As Of" if supplied, otherwise now
*/
define "Evaluation DateTime":
  Coalesce("As Of", Now())

/*
@description: The period in which a resulted HbA1c test counts as recent, ending at the evaluation
point
*/
define "Lookback Period":
  Interval["Evaluation DateTime" - "HbA1c Lookback", "Evaluation DateTime"]

/*
@description: True if the patient is 18 or older at the evaluation point
*/
define "Is Adult":
  AgeInYearsAt(date from "Evaluation DateTime") >= 18

/*
@description: Diabetes conditions that are clinically active and not refuted
*/
define "Active Diabetes":
  [Condition: "Diabetes"] C
    where C.isActive()
      and C.isNotRefuted()

/*
@description: True if the patient has at least one active, unrefuted diabetes condition
*/
define "Has Active Diabetes":
  exists "Active Diabetes"

/*
@description: HbA1c tests with a final, amended or corrected result
*/
define "Resulted HbA1c Tests":
  [Observation: "HbA1c Laboratory Test"] O
    where O.isResulted()

/*
@description: The resulted HbA1c test with the latest effective time
*/
define "Most Recent HbA1c":
  "Resulted HbA1c Tests".mostRecent()

/*
@description: When the most recent resulted HbA1c test was taken
*/
define "Most Recent HbA1c Date":
  end of "Most Recent HbA1c".effectiveInterval()

/*
@description: True if a resulted HbA1c test was taken within the lookback period
*/
define "Has Recent HbA1c":
  exists ("Resulted HbA1c Tests" O
    where end of O.effectiveInterval() during "Lookback Period"
  )

/*
@description: The applicability condition of the recommendation: an adult with active diabetes
and no recent resulted HbA1c test
*/
define "Recommendation Applies":
  "Is Adult"
    and "Has Active Diabetes"
    and not "Has Recent HbA1c"

/*
@description: Why the recommendation applies, for the proposed order's reason text
*/
define "Recommendation Rationale":
  if "Most Recent HbA1c Date" is null then
    'Patient has active diabetes and no resulted HbA1c test on record.'
  else
    'Patient has active diabetes and the most recent resulted HbA1c test ('
      + ToString(date from "Most Recent HbA1c Date")
      + ') is older than '
      + ToString("HbA1c Lookback".value)
      + ' '
      + "HbA1c Lookback".unit
      + '.'
