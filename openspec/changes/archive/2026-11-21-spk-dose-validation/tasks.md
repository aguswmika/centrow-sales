# Tasks

## 1. Controller validation

- [x] 1.1 In `lib/modules/sales/controllers/pricing_calculator_controller.dart` (`validateInputs`, chemical branch) move the `doseMinLimit`/`doseMaxLimit` checks (lines ~450-455) from `m.doseUsage` to `m.spkDoseUsage`, add `m.doseUsage.value <= 0` and `m.doseUsage.value < m.spkDoseUsage.value` checks, and update the messages: "Dosis SPK untuk X tidak boleh kurang dari batas minimum (N).", "Dosis SPK untuk X tidak boleh lebih dari batas maksimum (N).", "Dosis pricing untuk X harus lebih dari 0.", "Dosis pricing untuk X tidak boleh kurang dari Dosis SPK.". Verify with `flutter analyze`.
- [x] 1.2 In `test/modules/sales/controllers/pricing_calculator_controller_test.dart` add cases: SPK dose below min, SPK dose above max, pricing dose above max accepted, pricing dose equal to SPK accepted, pricing dose below SPK rejected, pricing dose 0 rejected; fix existing cases that now violate the rules. Verify with `flutter test test/modules/sales/controllers/pricing_calculator_controller_test.dart`.

## 2. Material tab UI (parallelizable with group 1, disjoint files)

- [x] 2.1 In `lib/modules/sales/views/widgets/pricing_calculator/pricing_material_tab.dart` move `min: row.doseMinLimit` / `max: row.doseMaxLimit` from the pricing dose `CounterInput` (~line 385) to the SPK dose `CounterInput` (~line 356, currently `min: 0.1`), give the pricing dose input `min: 0.1` and no max, rename the column header 'Dosis' to 'Dosis Pricing' (~line 98), and keep the "Min: .. - Max: .." hint (~line 335) attached to the SPK dose. Verify with `flutter analyze` and a widget test below.
- [x] 2.2 In `test/modules/sales/views/widgets/pricing_calculator_view_test.dart` update/add expectations for the "Dosis Pricing" header and for the limits being applied to the SPK dose input. Verify with `flutter test test/modules/sales/views/widgets/pricing_calculator_view_test.dart`.

## 3. Verification

- [ ] 3.1 Run `flutter analyze` and `flutter test` and confirm all pass.
- [ ] 3.2 (manual) On a device, add a chemical line, set Dosis SPK above the mapping maximum and confirm preview is blocked with the new message; set Dosis Pricing above the maximum with Dosis SPK in range and confirm preview and save succeed; set Dosis Pricing below Dosis SPK and confirm the block.
