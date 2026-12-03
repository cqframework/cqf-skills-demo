/*
@description: Shared status codes and fluent functions for Condition and Observation, used by the
logic libraries of the CQF Skills Demo IG.
*/
library DemoCommon version '0.1.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.1' called FHIRHelpers

codesystem "ConditionClinicalStatusCodes": 'http://terminology.hl7.org/CodeSystem/condition-clinical'
codesystem "ConditionVerificationStatusCodes": 'http://terminology.hl7.org/CodeSystem/condition-ver-status'

code "active": 'active' from "ConditionClinicalStatusCodes" display 'Active'
code "recurrence": 'recurrence' from "ConditionClinicalStatusCodes" display 'Recurrence'
code "relapse": 'relapse' from "ConditionClinicalStatusCodes" display 'Relapse'
code "refuted": 'refuted' from "ConditionVerificationStatusCodes" display 'Refuted'
code "entered-in-error": 'entered-in-error' from "ConditionVerificationStatusCodes" display 'Entered in Error'

/*
@description: Returns true if the condition's clinical status is active, recurrence or relapse
*/
define fluent function isActive(condition FHIR.Condition):
  condition.clinicalStatus ~ "active"
    or condition.clinicalStatus ~ "recurrence"
    or condition.clinicalStatus ~ "relapse"

/*
@description: Returns true unless the condition's verification status is refuted or entered in
error. A condition with no verification status is treated as not refuted.
*/
define fluent function isNotRefuted(condition FHIR.Condition):
  not (condition.verificationStatus ~ "refuted" or condition.verificationStatus ~ "entered-in-error")

/*
@description: Returns the condition's onset as an interval: a point interval for a dateTime, the
period for a Period, and null otherwise (an age, range or string onset, or none)
*/
define fluent function onsetInterval(condition FHIR.Condition):
  case
    when condition.onset is FHIR.dateTime then
      Interval[FHIRHelpers.ToDateTime(condition.onset as FHIR.dateTime), FHIRHelpers.ToDateTime(condition.onset as FHIR.dateTime)]
    when condition.onset is FHIR.Period then
      FHIRHelpers.ToInterval(condition.onset as FHIR.Period)
    else null as Interval<DateTime>
  end

/*
@description: Returns true if the observation has a final, amended or corrected status
*/
define fluent function isResulted(observation FHIR.Observation):
  observation.status in { 'final', 'amended', 'corrected' }

/*
@description: Returns the observation's effective time as an interval: a point interval for a
dateTime or instant, the period for a Period, and null otherwise
*/
define fluent function effectiveInterval(observation FHIR.Observation):
  case
    when observation.effective is FHIR.dateTime then
      Interval[FHIRHelpers.ToDateTime(observation.effective as FHIR.dateTime), FHIRHelpers.ToDateTime(observation.effective as FHIR.dateTime)]
    when observation.effective is FHIR.instant then
      Interval[FHIRHelpers.ToDateTime(observation.effective as FHIR.instant), FHIRHelpers.ToDateTime(observation.effective as FHIR.instant)]
    when observation.effective is FHIR.Period then
      FHIRHelpers.ToInterval(observation.effective as FHIR.Period)
    else null as Interval<DateTime>
  end

/*
@description: Returns the observation in the list whose effective time ends latest, or null if the
list is empty. Observations with no effective time sort first, so they are returned only if no
other observation has one.
*/
define fluent function mostRecent(observations List<FHIR.Observation>):
  Last(
    observations O
      return Tuple { observation: O, effectiveEnd: end of O.effectiveInterval() }
      sort by effectiveEnd
  ).observation
