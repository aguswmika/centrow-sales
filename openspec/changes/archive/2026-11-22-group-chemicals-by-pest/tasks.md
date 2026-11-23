# Tasks

## 1. Data

- [x] 1.1 Add `pestName` to `PricingSupplyRow` and fill it in `addSupplyRow` and `loadExistingPricing`
- [x] 1.2 Add optional `pestName` to `PricingDetailSupplyDto` (parse `pest_name` / `pest.name`) and `PricingDetailSupply`

## 2. View

- [x] 2.1 Group chemicals by pest in `PricingSupplyTab` with a "Hama: <name>" header; null group last
- [x] 2.2 Run `rtk flutter analyze` and `rtk dart format`

## 3. Follow-up

- [ ] 3.1 Confirm with backend that the pricing detail response returns the pest
- [x] 3.2 Add tests for grouping order and the no-pest case
