## ADDED Requirements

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
