# Proposal

## Why

When adding a chemical, the picker shows the target pest ("Hama: ..."), but the pest is dropped once the row is added to pricing. With many chemicals mapped to different pests, the material tab is hard to scan and users cannot tell which pest a chemical line targets.

## What Changes

- Carry the target pest name onto each chemical supply line (from the selected product mapping, or from the saved pricing detail when present).
- Group chemical lines in the material tab by target pest, with a "Hama: <name>" header per group. Lines without a pest go last without a header.
- Display only: no change to calculation, request payload, or validation.

## Capabilities

### New Capabilities

### Modified Capabilities
- `pricing-supply-methods-and-visits`: chemical supply lines are displayed grouped by target pest.

## Impact

- `PricingSupplyRow`, `PricingCalculatorController.addSupplyRow` / `loadExistingPricing`
- `PricingDetailSupplyDto` / `PricingDetailSupply` (optional `pest_name` / `pest.name`)
- `pricing_material_tab.dart` (grouping and header widget)
- Assumption: the pricing detail API may not return the pest; such lines show ungrouped.
