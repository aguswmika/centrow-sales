# Proposal

## Why

Backend (`centrow`, change `spk-dose-validation`) memindahkan batas dosis master dari dosis pricing (`dose_usage`) ke dosis SPK (`spk_dose_usage`) dan menambah aturan `dose_usage >= spk_dose_usage`. Kalkulator pricing di aplikasi ini masih memeriksa batas master pada dosis pricing, sehingga validasi klien berbeda dari backend: nilai yang sah ditolak di layar, dan nilai yang tidak sah baru ditolak setelah dikirim.

## What Changes

- `validateInputs` memeriksa batas min/max master terhadap Dosis SPK, bukan Dosis Pricing.
- Dosis Pricing hanya divalidasi `> 0` dan tidak boleh kurang dari Dosis SPK (`>=`, nilai sama boleh).
- Input Dosis Pricing di tab bahan tidak lagi memakai `min`/`max` master; input Dosis SPK memakainya.
- Label kolom "Dosis" menjadi "Dosis Pricing"; pesan validasi memakai istilah Dosis Pricing dan Dosis SPK.
- Nilai awal tidak berubah (keduanya `defaultDose ?? doseMinLimit`), sehingga sudah memenuhi aturan `>=`.
- Tidak ada perubahan kontrak API: nama field `dose_usage` dan `spk_dose_usage` tetap.

## Capabilities

### New Capabilities

_(tidak ada)_

### Modified Capabilities

- `pricing-supply-methods-and-visits`: requirement "Configure and validate SPK dose usage on chemical supply lines" berubah; batas master berlaku pada Dosis SPK, Dosis Pricing `> 0` dan `>=` Dosis SPK.

## Impact

- `lib/modules/sales/controllers/pricing_calculator_controller.dart` (`validateInputs`).
- `lib/modules/sales/views/widgets/pricing_calculator/pricing_material_tab.dart` (batas input dan label).
- Test di `test/` yang menyentuh `validateInputs` atau tab bahan, bila ada.
- Bergantung pada change `spk-dose-validation` di repo `centrow`; backend tetap sumber kebenaran, validasi di sini hanya umpan balik cepat.
