# Design

## Context

`ProductMapping` already carries `pestId`/`pestName` and the picker shows it, but `PricingSupplyRow` did not keep it. Chemicals are already split from tools in `PricingSupplyTab.build`.

## Goals / Non-Goals

**Goals:**
- Show chemical lines grouped by target pest.

**Non-Goals:**
- Per-pest subtotals, sending pest in the request, or changing uniqueness (rows stay unique by `productMappingId`).

## Decisions

- Add nullable `pestName` to `PricingSupplyRow`, the detail DTO and entity; group by name in the view via a pure helper (`_groupByPest`) preserving first-seen order, null group last. Name-based grouping avoids needing `pestId` on saved data.
- Parse `pest_name` / `pest.name` tolerantly in the DTO, matching how treatment method is parsed.

## Risks / Trade-offs

- If the API does not return the pest on saved pricing, restored lines appear ungrouped. Backend confirmation is needed.
- Grouping by name merges distinct pests sharing a name; acceptable for display.
