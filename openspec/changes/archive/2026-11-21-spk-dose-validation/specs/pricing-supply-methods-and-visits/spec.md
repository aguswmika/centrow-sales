## MODIFIED Requirements

### Requirement: Configure and validate SPK dose usage on chemical supply lines
The system SHALL require and validate a positive number for `spk_dose_usage` (> 0, shown as "Dosis SPK") on all chemical supply lines (`supply_type: 1`), representing the actual dosage printed on the SPK document, while excluding `spk_dose_usage` from tool supply lines (`supply_type: 2`). The system SHALL validate `spk_dose_usage` against the dose limits of the line's product mapping: it MUST NOT be less than the minimum limit nor greater than the maximum limit when the mapping defines them. The system SHALL require `dose_usage` (shown as "Dosis Pricing") to be greater than 0, MUST NOT validate it against the product mapping's dose limits, and SHALL require it to be greater than or equal to `spk_dose_usage`. The Dosis SPK input SHALL be bounded by the mapping's limits and the Dosis Pricing input SHALL NOT.

#### Scenario: Chemical line specifies valid SPK dose
- **WHEN** user inputs a positive number within the mapping's limits for SPK dose on a chemical supply line
- **THEN** the system accepts the value, shares the dose unit of measure (`dose_unit_id` / `uom_code`) with `dose_usage`, and transmits `spk_dose_usage` in pricing preview, save, and addendum payloads without altering calculated line costs or totals

#### Scenario: Initializing SPK dose defaults from dose usage
- **WHEN** user adds a new chemical supply line from a product mapping or loads an existing pricing line where `spk_dose_usage` is not explicitly set
- **THEN** the system initializes `spk_dose_usage` to the value of `dose_usage`

#### Scenario: Chemical line lacks valid SPK dose
- **WHEN** user enters zero, a negative number, or clears the SPK dose input on a chemical supply line
- **THEN** the system blocks pricing preview and save, displaying a validation error indicating that Dosis SPK must be greater than 0

#### Scenario: SPK dose outside the master limits
- **WHEN** user enters a Dosis SPK below the product mapping's minimum limit or above its maximum limit on a chemical supply line
- **THEN** the system blocks pricing preview and save, displaying a validation error indicating the Dosis SPK is below the minimum or above the maximum limit

#### Scenario: Pricing dose above the master maximum
- **WHEN** user enters a Dosis Pricing above the product mapping's maximum limit while the Dosis SPK is within the limits and not greater than the Dosis Pricing
- **THEN** the system accepts the value and does not show a limit error

#### Scenario: Pricing dose below the SPK dose
- **WHEN** user enters a Dosis Pricing lower than the Dosis SPK on a chemical supply line
- **THEN** the system blocks pricing preview and save, displaying a validation error indicating that Dosis Pricing must not be less than Dosis SPK

#### Scenario: Pricing dose equal to the SPK dose
- **WHEN** user enters a Dosis Pricing equal to the Dosis SPK
- **THEN** the system accepts the values
