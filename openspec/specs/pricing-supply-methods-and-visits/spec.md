## Purpose

Defines requirements for capturing total contract visit counts in pricing calculation headers and specifying treatment methods, work areas, notes, and tool installation units on supply lines.

## Requirements

### Requirement: Configure contract total visits on pricing calculation
The system SHALL require and capture a positive integer `total_visits` on proposal pricing calculations alongside duration in months and visit frequency.

#### Scenario: User configures positive total visits
- **WHEN** user inputs a positive integer value (e.g. 12) for Total Kunjungan in the pricing parameter bar
- **THEN** the system updates the pricing calculation state and sends `total_visits` in preview and save requests

#### Scenario: Submitting pricing with non-positive total visits
- **WHEN** user attempts to preview or save pricing while Total Kunjungan is empty, zero, or negative
- **THEN** the system blocks submission and indicates that Total Kunjungan must be greater than 0

### Requirement: Specify treatment method, work area, and notes on supply lines
The system SHALL require an active treatment method to be assigned on every supply line (both chemical and tool lines), and allow users to specify an optional work area (`area_kerja`) and notes.

#### Scenario: Chemical supply line with required method, area, and notes
- **WHEN** user configures a chemical supply line
- **THEN** the system requires an active treatment method to be associated with the line, and allows entering a free-text work area (e.g. "Dapur") and notes (e.g. "Fokus area lembab")

#### Scenario: Tool supply line with required method, area, and notes
- **WHEN** user configures a tool supply line
- **THEN** the system requires selecting an active treatment method from the picker before or upon adding the tool, and allows entering a work area and notes

#### Scenario: Missing treatment method blocks pricing submission
- **WHEN** user attempts to preview or save pricing or contract addendums while any chemical or tool supply line lacks an assigned treatment method
- **THEN** the system blocks submission and displays a validation error indicating that the treatment method is required for that supply line

### Requirement: Require and validate installed units on tool supply lines
The system SHALL require and validate a positive integer for `installed_units` on all tool supply lines (`supply_type: 2`), while excluding `installed_units` from chemical supply lines.

#### Scenario: Tool line has valid installed units
- **WHEN** user inputs a positive integer for installed units on a tool line
- **THEN** the system accepts the value and includes `installed_units` in the supply line payload for preview and save operations

#### Scenario: Tool line lacks valid installed units
- **WHEN** user leaves installed units empty or enters a value less than 1 on a tool supply line
- **THEN** the system blocks pricing preview and save, displaying an error that installed units must be filled with a value greater than 0

### Requirement: Configure schedule work order type on pricing calculation
The system SHALL require and capture `schedule_work_order_type` (`1` for Routine, `2` for Station) on proposal pricing calculations alongside duration in months, visit frequency, and total visits.

#### Scenario: User selects Routine or Station work order type
- **WHEN** user configures pricing and selects Routine (`1`) or Station (`2`) in the pricing parameter header
- **THEN** the system updates the pricing calculation state and includes `schedule_work_order_type` in the request payload for pricing preview and save

#### Scenario: Submitting pricing defaults to Routine when unset
- **WHEN** a new pricing calculation is initialized without an explicit work order type selection
- **THEN** the system defaults `schedule_work_order_type` to `1` (Routine)

#### Scenario: Loading existing pricing restores saved work order type
- **WHEN** user loads an existing proposal pricing calculation from the server
- **THEN** the system restores the saved `schedule_work_order_type` into the calculator state and UI selector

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

### Requirement: Treatment method is shown on supply lines when editing
The system SHALL show the treatment method badge on a supply line whenever the line has a treatment method id, including when an existing pricing is opened for editing. The badge label SHALL be the method name; when the name is empty, the method code; when both are empty, "Metode terpilih". The system SHALL read the name and code from `treatment_method {id, code, name}` of the pricing detail response, and SHALL show "+ Pilih Metode (Wajib)" only when the line has no method id. A line with a method id SHALL pass the required-method validation without the user choosing again.

#### Scenario: Method restored on edit
- **WHEN** the user opens an existing pricing whose chemical line has `treatment_method` with code "CF" and name "Cold Fog"
- **THEN** the line shows the "Cold Fog" badge and not "+ Pilih Metode (Wajib)"

#### Scenario: Only the id is known
- **WHEN** the response has `treatment_method_id` for a line but no `treatment_method` object
- **THEN** the line shows the badge "Metode terpilih" and saving does not fail the required-method check

#### Scenario: No method
- **WHEN** a supply line has no treatment method id
- **THEN** the line shows "+ Pilih Metode (Wajib)" and the required-method validation fails on save

#### Scenario: Changing the method
- **WHEN** the user taps the badge of a restored line and picks another method
- **THEN** the badge shows the new method and the request carries the new method id

### Requirement: Chemical supply lines are grouped by target pest
The system SHALL display chemical supply lines in the material tab grouped by target pest, with a header "Hama: <pest name>" above each group. Groups SHALL be ordered by first appearance of the pest among the lines; lines without a pest name SHALL be shown last without a header. The pest name SHALL come from the selected product mapping when a line is added, and from `pest_name` or `pest.name` of the pricing detail response when an existing pricing is opened. Grouping SHALL NOT affect calculation, validation, or the request payload.

#### Scenario: Lines grouped by pest
- **WHEN** the user adds chemicals mapped to pest "Kecoa", then "Tikus", then another mapped to "Kecoa"
- **THEN** the tab shows a "Hama: Kecoa" group with two lines followed by a "Hama: Tikus" group with one line

#### Scenario: Line without a pest
- **WHEN** a chemical line has no pest name, such as one restored from a response without pest data
- **THEN** the line is shown after all pest groups without a header

#### Scenario: Tools unaffected
- **WHEN** the pricing has tool supply lines
- **THEN** tools remain in their own table and are not grouped by pest
