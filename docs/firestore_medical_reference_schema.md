# LabMate Firestore Medical Reference Schema

This schema is designed for a rules-based reference dataset. It does not provide diagnosis and should only support safe educational interpretation.

## Collections

### `medical_tests`
Primary catalog of supported lab tests.

Document ID:
- `cbc`
- `hemoglobin`
- `wbc`
- `platelets`
- `fasting_blood_glucose`
- `hba1c`
- `total_cholesterol`
- `ldl`
- `hdl`
- `triglycerides`

Fields:
- `name`: string
- `shortName`: string
- `category`: string
- `sampleType`: string
- `fastingRequired`: bool
- `fastingDurationHours`: number
- `unit`: string
- `searchKeywords`: string[]
- `active`: bool
- `disclaimer`: string

Example:
```json
{
  "name": "Fasting Blood Glucose",
  "shortName": "FBG",
  "category": "Metabolic",
  "sampleType": "Blood",
  "fastingRequired": true,
  "fastingDurationHours": 8,
  "unit": "mg/dL",
  "searchKeywords": ["glucose", "blood sugar", "fasting glucose", "fbg"],
  "active": true,
  "disclaimer": "Reference information only. Not a diagnosis."
}
```

### `reference_ranges`
Safe comparison ranges used for low/normal/high classification.

Document ID:
- `cbc_adult_general`
- `hemoglobin_adult_general`
- `wbc_adult_general`
- `platelets_adult_general`
- `fasting_blood_glucose_adult_general`
- `hba1c_adult_general`
- `total_cholesterol_adult_general`
- `ldl_adult_general`
- `hdl_adult_general`
- `triglycerides_adult_general`

Fields:
- `testId`: string
- `audience`: string
- `low`: number or null
- `high`: number or null
- `normalText`: string
- `unit`: string

### `critical_thresholds`
Thresholds for critical alerts only.

Document ID:
- `${testId}_critical`

Fields:
- `testId`: string
- `criticalLow`: number or null
- `criticalHigh`: number or null
- `alertMessage`: string
- `unit`: string

### `pre_test_instructions`
Preparation guidance shown before a test.

Document ID:
- `${testId}_instructions`

Fields:
- `testId`: string
- `fastingRequired`: bool
- `fastingDurationHours`: number
- `sampleType`: string
- `instructions`: string[]

### `restrictions`
Food, drink, medication, and behavior restrictions.

Document ID:
- `${testId}_restrictions`

Fields:
- `testId`: string
- `foodRestrictions`: string[]
- `medicationRestrictions`: string[]
- `otherRestrictions`: string[]

### `simple_explanations`
General educational explanations for low/high results.

Document ID:
- `${testId}_simple_explanations`

Fields:
- `testId`: string
- `lowExplanation`: string
- `highExplanation`: string
- `generalExplanation`: string
- `disclaimer`: string

### `lifestyle_recommendations`
Non-diagnostic recommendations tied to a test.

Document ID:
- `${testId}_lifestyle`

Fields:
- `testId`: string
- `dietAdvice`: string[]
- `physicalActivityAdvice`: string[]
- `generalLifestyleAdvice`: string[]
- `disclaimer`: string

## Result Interpretation Mapping

Given a result value:

1. Read the matching `reference_ranges` document.
2. Classify:
   - `low` if `value < low`
   - `normal` if `low <= value <= high`
   - `high` if `value > high`
3. Read `critical_thresholds`:
   - `criticalAlert = true` if `value <= criticalLow` or `value >= criticalHigh`
4. Read `simple_explanations` and `lifestyle_recommendations`.

## Recommended Firestore Relationship Key

Use `testId` to join:
- `medical_tests`
- `reference_ranges`
- `critical_thresholds`
- `pre_test_instructions`
- `restrictions`
- `simple_explanations`
- `lifestyle_recommendations`

## Notes

- Keep all interpretations rules-based and educational.
- Avoid diagnosis wording.
- Always show a disclaimer in the UI.
