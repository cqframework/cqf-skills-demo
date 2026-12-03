/*
@description: Case-specific tests for DiabetesHbA1cMonitoring and DiabetesHbA1cTesting (and, through
them, DemoCommon). Run it against the test cases in input/tests/Library/DiabetesHbA1cMonitoringTests
with "As Of" set to 2026-12-01 (input/tests/config.jsonc); the measure uses its default measurement
period, calendar year 2026. Every test is true when it passes; _Passed combines them.
*/
library DiabetesHbA1cMonitoringTests version '0.1.0'

using FHIR version '4.0.1'

include FHIRHelpers version '4.0.1' called FHIRHelpers
include DiabetesHbA1cMonitoring version '0.1.0' called Logic
include DiabetesHbA1cTesting version '0.1.0' called MeasureLogic

context Patient

/*
@description: The test case label, read from the patient's first given name
*/
define "Case":
  First(Patient.name.given).value

define "Known Cases":
  { 'due-no-hba1c', 'due-old-hba1c', 'recent-hba1c', 'preliminary-only', 'resolved-diabetes',
    'no-diabetes', 'child-diabetes' }

define TestCaseIsKnown:
  "Case" in "Known Cases"

define TestRecommendationApplies:
  case "Case"
    when 'due-no-hba1c' then Logic."Recommendation Applies" is true
    when 'due-old-hba1c' then Logic."Recommendation Applies" is true
    when 'recent-hba1c' then Logic."Recommendation Applies" is false
    when 'preliminary-only' then Logic."Recommendation Applies" is true
    when 'resolved-diabetes' then Logic."Recommendation Applies" is false
    when 'no-diabetes' then Logic."Recommendation Applies" is false
    when 'child-diabetes' then Logic."Recommendation Applies" is false
    else false
  end

define TestHasActiveDiabetes:
  case "Case"
    when 'resolved-diabetes' then Logic."Has Active Diabetes" is false
    when 'no-diabetes' then Logic."Has Active Diabetes" is false
    else Logic."Has Active Diabetes" is true
  end

define TestMostRecentHbA1cDate:
  case "Case"
    when 'due-no-hba1c' then Logic."Most Recent HbA1c Date" is null
    when 'due-old-hba1c' then date from Logic."Most Recent HbA1c Date" = @2026-03-10
    when 'recent-hba1c' then date from Logic."Most Recent HbA1c Date" = @2026-09-15
    // The preliminary result on 2026-10-01 is not resulted, so the 2025 final result is the latest
    when 'preliminary-only' then date from Logic."Most Recent HbA1c Date" = @2025-11-01
    else true
  end

define TestRationale:
  case "Case"
    when 'due-no-hba1c' then Logic."Recommendation Rationale"
      = 'Patient has active diabetes and no resulted HbA1c test on record.'
    when 'due-old-hba1c' then Logic."Recommendation Rationale"
      = 'Patient has active diabetes and the most recent resulted HbA1c test (2026-03-10) is older than 6 months.'
    else true
  end

define TestInitialPopulation:
  case "Case"
    when 'due-no-hba1c' then MeasureLogic."Initial Population" is true
    when 'due-old-hba1c' then MeasureLogic."Initial Population" is true
    when 'recent-hba1c' then MeasureLogic."Initial Population" is true
    when 'preliminary-only' then MeasureLogic."Initial Population" is true
    when 'resolved-diabetes' then MeasureLogic."Initial Population" is false
    when 'no-diabetes' then MeasureLogic."Initial Population" is false
    when 'child-diabetes' then MeasureLogic."Initial Population" is false
    else false
  end

define TestNumerator:
  case "Case"
    when 'due-no-hba1c' then MeasureLogic."Numerator" is false
    // Tested on 2026-03-10: meets the annual measure, though the recommendation says a test is due
    when 'due-old-hba1c' then MeasureLogic."Numerator" is true
    when 'recent-hba1c' then MeasureLogic."Numerator" is true
    // The only 2026 result is preliminary; the final result is from 2025
    when 'preliminary-only' then MeasureLogic."Numerator" is false
    when 'resolved-diabetes' then MeasureLogic."Numerator" is false
    when 'no-diabetes' then MeasureLogic."Numerator" is false
    when 'child-diabetes' then MeasureLogic."Numerator" is false
    else false
  end

define _Passed:
  TestCaseIsKnown
    and TestRecommendationApplies
    and TestHasActiveDiabetes
    and TestMostRecentHbA1cDate
    and TestRationale
    and TestInitialPopulation
    and TestNumerator
