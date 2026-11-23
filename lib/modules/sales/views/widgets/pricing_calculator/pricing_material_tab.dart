import 'package:material_ui/material_ui.dart';
import 'package:signals_flutter/signals_flutter.dart';
import 'package:centrow_sales/shared/theme/app_colors.dart';
import 'package:centrow_sales/shared/theme/app_radius.dart';
import 'package:centrow_sales/shared/widgets/counter_input.dart';
import 'package:centrow_sales/modules/sales/controllers/pricing_calculator_controller.dart';
import 'package:centrow_sales/modules/sales/entities/product.dart';
import 'package:centrow_sales/modules/pc/entities/product_mapping.dart';
import 'package:centrow_sales/modules/pc/entities/treatment_method.dart';
import 'package:centrow_sales/modules/sales/views/widgets/product_picker_sheet.dart';
import 'package:centrow_sales/modules/sales/views/widgets/product_mapping_picker_sheet.dart';
import 'package:centrow_sales/modules/sales/views/widgets/treatment_method_picker_sheet.dart';
import 'pricing_utils.dart';

class PricingSupplyTab extends StatelessWidget {
  final PricingCalculatorController controller;
  final bool isReadOnly;

  const PricingSupplyTab({
    super.key,
    required this.controller,
    this.isReadOnly = false,
  });

  Future<void> _handleAddSupply(BuildContext context) async {
    final method = await showModalBottomSheet<TreatmentMethod>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TreatmentMethodPickerSheet(),
    );
    if (method == null) return;
    if (!context.mounted) return;

    final mapping = await showModalBottomSheet<ProductMapping>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ProductMappingPickerSheet(treatmentMethodId: method.id),
    );
    if (mapping != null && context.mounted) {
      controller.addSupplyRow(mapping);
    }
  }

  Future<void> _handleAddTool(BuildContext context) async {
    // Step 1: pick treatment method
    final method = await showModalBottomSheet<TreatmentMethod>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const TreatmentMethodPickerSheet(),
    );
    if (method == null) return;
    if (!context.mounted) return;

    // Step 2: pick tool product
    final result = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ProductPickerSheet(kind: 2),
    );
    if (result != null && context.mounted) {
      // Add the row with the method already attached
      if (controller.supplies.any((m) => m.id == result.id)) return;
      controller.supplies.add(
        PricingSupplyRow(
          id: result.id,
          title: result.name,
          code: result.code,
          uomCode: result.uomCode,
          uomName: result.uomName.isNotEmpty ? result.uomName : result.uomCode,
          kind: 2,
          initialProductMappingId: result.id,
          initialInstalledUnits: 1,
          initialTreatmentMethodId: method.id,
          initialTreatmentMethodName: method.name,
          initialTreatmentMethodCode: method.code,
          contractMonthsRef: controller.contractMonths,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final chemicals = controller.supplies
            .where((m) => m.kind == 1)
            .toList();
        final tools = controller.supplies.where((m) => m.kind == 2).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (chemicals.isNotEmpty || tools.isEmpty) ...[
              buildTableHeader(
                [
                  'Bahan Kimia',
                  'Dosis (Pricing)',
                  'Dosis (SPK)',
                  'Volume Pengaplikasian',
                  'Frekuensi',
                  '',
                ],
                flexes: const [4, 3, 3, 3, 2],
                accents: const [null, AppColors.brand, AppColors.warn],
              ),
              for (final group in _groupByPest(chemicals)) ...[
                if (group.key != null) _PestGroupHeader(name: group.key!),
                for (final row in group.value)
                  PricingSupplyRowWidget(
                    key: ObjectKey(row),
                    row: row,
                    controller: controller,
                    hasUnitColumn: true,
                    isReadOnly: isReadOnly,
                  ),
              ],
            ],
            if (tools.isNotEmpty) ...[
              if (chemicals.isNotEmpty) const SizedBox(height: 16.0),
              buildTableHeader(
                [
                  'Nama Alat',
                  'Qty (Pricing)',
                  'Terpasang (SPK)',
                  'Frekuensi',
                  '',
                ],
                flexes: const [4, 2, 2, 2],
                accents: const [null, AppColors.brand, AppColors.warn],
              ),
              for (final row in tools)
                PricingToolRowWidget(
                  key: ObjectKey(row),
                  row: row,
                  controller: controller,
                  isReadOnly: isReadOnly,
                ),
            ],
            if (!isReadOnly)
              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: const BoxDecoration(
                  color: AppColors.subtle,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    buildAddBtn(
                      'Tambah Bahan Kimia',
                      () => _handleAddSupply(context),
                    ),
                    const SizedBox(width: 12.0),
                    buildAddBtn('Tambah Alat', () => _handleAddTool(context)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Groups chemicals by target pest (display only), keeping first-seen order.
/// Rows without a pest go under a `null` key, placed last.
List<MapEntry<String?, List<PricingSupplyRow>>> _groupByPest(
  List<PricingSupplyRow> rows,
) {
  final groups = <String?, List<PricingSupplyRow>>{};
  for (final r in rows) {
    final name = (r.pestName?.trim().isEmpty ?? true)
        ? null
        : r.pestName!.trim();
    groups.putIfAbsent(name, () => []).add(r);
  }
  final entries = groups.entries.toList();
  entries.sort((a, b) => (a.key == null ? 1 : 0) - (b.key == null ? 1 : 0));
  return entries;
}

class _PestGroupHeader extends StatelessWidget {
  final String name;
  const _PestGroupHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      decoration: const BoxDecoration(
        color: AppColors.subtle,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Text(
        'Hama: $name',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }
}

String _treatmentMethodLabel(String? name, String? code) {
  if (name != null && name.isNotEmpty) return name;
  if (code != null && code.isNotEmpty) return code;
  return 'Metode terpilih';
}

class PricingSupplyRowWidget extends StatelessWidget {
  final PricingSupplyRow row;
  final PricingCalculatorController controller;
  final bool hasUnitColumn;
  final bool isReadOnly;

  const PricingSupplyRowWidget({
    super.key,
    required this.row,
    required this.controller,
    this.hasUnitColumn = false,
    this.isReadOnly = false,
  });

  /// Short unit code (e.g. "ML") used for the min/max dose hint.
  String _getDoseUnitCode() {
    if (row.doseUnitId.value.isNotEmpty) {
      final matched = controller.uoms.value
          .where((u) => u.id == row.doseUnitId.value)
          .firstOrNull;
      if (matched != null && matched.code.isNotEmpty) return matched.code;
    }
    return row.uomCode;
  }

  String _getDoseUnitDisplayName() {
    if (row.doseUnitId.value.isNotEmpty) {
      final matched = controller.uoms.value
          .where((u) => u.id == row.doseUnitId.value)
          .firstOrNull;
      if (matched != null && matched.name.isNotEmpty) return matched.name;
    }
    if (row.uomName != null && row.uomName!.isNotEmpty) {
      return row.uomName!;
    }
    final matchedByCode = controller.uoms.value
        .where((u) => u.code.toLowerCase() == row.uomCode.toLowerCase())
        .firstOrNull;
    if (matchedByCode != null && matchedByCode.name.isNotEmpty) {
      return matchedByCode.name;
    }
    return row.uomCode;
  }

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final doseUnitDisplay = _getDoseUnitDisplayName();
        final doseUnitCode = _getDoseUnitCode();
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.title,
                          style: const TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Wrap(
                          spacing: 6.0,
                          runSpacing: 4.0,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (row.code.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6.0,
                                  vertical: 2.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brand05,
                                  border: Border.all(color: AppColors.brand10),
                                  borderRadius: AppRadius.borderSm,
                                ),
                                child: Text(
                                  row.code,
                                  style: const TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brand,
                                  ),
                                ),
                              ),
                            if (row.treatmentMethodId.value != null &&
                                row.treatmentMethodId.value!.isNotEmpty)
                              // Tappable badge to SWITCH method
                              InkWell(
                                onTap: !isReadOnly
                                    ? () async {
                                        final method =
                                            await showModalBottomSheet<
                                              TreatmentMethod
                                            >(
                                              context: context,
                                              isScrollControlled: true,
                                              builder: (_) =>
                                                  const TreatmentMethodPickerSheet(),
                                            );
                                        if (method != null) {
                                          row.treatmentMethodId.value =
                                              method.id;
                                          row.treatmentMethodName.value =
                                              method.name;
                                          row.treatmentMethodCode.value =
                                              method.code;
                                        }
                                      }
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6.0,
                                    vertical: 2.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.subtle,
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: AppRadius.borderSm,
                                  ),
                                  child: Text(
                                    _treatmentMethodLabel(
                                      row.treatmentMethodName.value,
                                      row.treatmentMethodCode.value,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.0,
                                      color: AppColors.sec,
                                    ),
                                  ),
                                ),
                              )
                            else if (!isReadOnly)
                              // Warning badge: no method selected yet
                              InkWell(
                                onTap: () async {
                                  final method =
                                      await showModalBottomSheet<
                                        TreatmentMethod
                                      >(
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (_) =>
                                            const TreatmentMethodPickerSheet(),
                                      );
                                  if (method != null) {
                                    row.treatmentMethodId.value = method.id;
                                    row.treatmentMethodName.value = method.name;
                                    row.treatmentMethodCode.value = method.code;
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6.0,
                                    vertical: 2.0,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.warn),
                                    borderRadius: AppRadius.borderSm,
                                  ),
                                  child: const Text(
                                    '+ Pilih Metode (Wajib)',
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      color: AppColors.warn,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        if (row.doseMinLimit != null &&
                            row.doseMaxLimit != null) ...[
                          const SizedBox(height: 4.0),
                          Text(
                            'Min: ${row.doseMinLimit} $doseUnitCode - Max: ${row.doseMaxLimit} $doseUnitCode',
                            style: const TextStyle(
                              fontSize: 11.0,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: CounterInput(
                            initialValue: row.doseUsage.value,
                            min: row.spkDoseUsage.value > 0.1
                                ? row.spkDoseUsage.value
                                : 0.1,
                            accent: AppColors.brand,
                            enabled: !isReadOnly,
                            onChanged: (val) {
                              row.doseUsage.value = val;
                            },
                          ),
                        ),
                        if (hasUnitColumn) ...[
                          const SizedBox(width: 4.0),
                          Text(
                            doseUnitDisplay,
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: CounterInput(
                            initialValue: row.spkDoseUsage.value,
                            min: row.doseMinLimit ?? 0.1,
                            max: row.doseMaxLimit,
                            accent: AppColors.warn,
                            enabled: !isReadOnly,
                            onChanged: (val) {
                              batch(() {
                                row.spkDoseUsage.value = val;
                                // SPK dose is the floor for the pricing dose.
                                if (row.doseUsage.value < val) {
                                  row.doseUsage.value = val;
                                }
                              });
                            },
                          ),
                        ),
                        if (hasUnitColumn) ...[
                          const SizedBox(width: 4.0),
                          Text(
                            doseUnitDisplay,
                            style: const TextStyle(
                              fontSize: 12.0,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 3,
                    child: Row(
                      children: [
                        Expanded(
                          child: CounterInput(
                            initialValue: row.applicationVolume.value,
                            enabled: !isReadOnly,
                            onChanged: (val) {
                              row.applicationVolume.value = val;
                            },
                          ),
                        ),
                        if (hasUnitColumn) ...[
                          const SizedBox(width: 4.0),
                          SignalBuilder(
                            builder: (context) {
                              final items = controller.uoms.value;
                              final val =
                                  row.applicationVolumeUnitId.value.isEmpty
                                  ? (items.isNotEmpty ? items.first.id : null)
                                  : row.applicationVolumeUnitId.value;
                              return DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: val,
                                  isDense: true,
                                  icon: const Icon(
                                    Icons.arrow_drop_down,
                                    size: 16,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 12.0,
                                    color: AppColors.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  items: items.map((uom) {
                                    return DropdownMenuItem<String>(
                                      value: uom.id,
                                      child: Text(
                                        uom.name.isNotEmpty
                                            ? uom.name
                                            : uom.code,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: isReadOnly
                                      ? null
                                      : (newVal) {
                                          if (newVal != null) {
                                            row.applicationVolumeUnitId.value =
                                                newVal;
                                          }
                                        },
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 2,
                    child: CounterInput(
                      initialValue: row.freq.value,
                      min: 1,
                      enabled: !isReadOnly,
                      onChanged: (val) {
                        row.freq.value = val;
                      },
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  if (!isReadOnly)
                    SizedBox(
                      width: 30.0,
                      height: 30.0,
                      child: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.muted,
                          size: 18.0,
                        ),
                        onPressed: () {
                          controller.supplies.remove(row);
                        },
                      ),
                    )
                  else
                    const SizedBox(width: 30.0),
                ],
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: row.areaKerja.value,
                      enabled: !isReadOnly,
                      style: const TextStyle(fontSize: 12.0),
                      decoration: const InputDecoration(
                        hintText: 'Area kerja (opsional)',
                        hintStyle: TextStyle(
                          fontSize: 11.0,
                          color: AppColors.muted,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) => row.areaKerja.value = val,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: TextFormField(
                      initialValue: row.note.value,
                      enabled: !isReadOnly,
                      style: const TextStyle(fontSize: 12.0),
                      decoration: const InputDecoration(
                        hintText: 'Catatan (opsional)',
                        hintStyle: TextStyle(
                          fontSize: 11.0,
                          color: AppColors.muted,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) => row.note.value = val,
                    ),
                  ),
                  const SizedBox(width: 38.0),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class PricingToolRowWidget extends StatelessWidget {
  final PricingSupplyRow row;
  final PricingCalculatorController controller;
  final bool isReadOnly;

  const PricingToolRowWidget({
    super.key,
    required this.row,
    required this.controller,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(bottom: BorderSide(color: AppColors.border)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row.title,
                          style: const TextStyle(
                            fontSize: 14.0,
                            fontWeight: FontWeight.w600,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 4.0),
                        Wrap(
                          spacing: 6.0,
                          runSpacing: 4.0,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (row.code.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6.0,
                                  vertical: 2.0,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.brand05,
                                  border: Border.all(color: AppColors.brand10),
                                  borderRadius: AppRadius.borderSm,
                                ),
                                child: Text(
                                  row.code,
                                  style: const TextStyle(
                                    fontSize: 11.0,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.brand,
                                  ),
                                ),
                              ),
                            if (row.treatmentMethodId.value != null &&
                                row.treatmentMethodId.value!.isNotEmpty)
                              // Tappable badge to SWITCH method (no close/clear)
                              InkWell(
                                onTap: !isReadOnly
                                    ? () async {
                                        final method =
                                            await showModalBottomSheet<
                                              TreatmentMethod
                                            >(
                                              context: context,
                                              isScrollControlled: true,
                                              builder: (_) =>
                                                  const TreatmentMethodPickerSheet(),
                                            );
                                        if (method != null) {
                                          row.treatmentMethodId.value =
                                              method.id;
                                          row.treatmentMethodName.value =
                                              method.name;
                                          row.treatmentMethodCode.value =
                                              method.code;
                                        }
                                      }
                                    : null,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6.0,
                                    vertical: 2.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.subtle,
                                    border: Border.all(color: AppColors.border),
                                    borderRadius: AppRadius.borderSm,
                                  ),
                                  child: Text(
                                    _treatmentMethodLabel(
                                      row.treatmentMethodName.value,
                                      row.treatmentMethodCode.value,
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.0,
                                      color: AppColors.sec,
                                    ),
                                  ),
                                ),
                              )
                            else if (!isReadOnly)
                              // Warning badge: no method selected yet
                              InkWell(
                                onTap: () async {
                                  final method =
                                      await showModalBottomSheet<
                                        TreatmentMethod
                                      >(
                                        context: context,
                                        isScrollControlled: true,
                                        builder: (_) =>
                                            const TreatmentMethodPickerSheet(),
                                      );
                                  if (method != null) {
                                    row.treatmentMethodId.value = method.id;
                                    row.treatmentMethodName.value = method.name;
                                    row.treatmentMethodCode.value = method.code;
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6.0,
                                    vertical: 2.0,
                                  ),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.warn),
                                    borderRadius: AppRadius.borderSm,
                                  ),
                                  child: const Text(
                                    '+ Pilih Metode (Wajib)',
                                    style: TextStyle(
                                      fontSize: 10.0,
                                      color: AppColors.warn,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 2,
                    child: CounterInput(
                      initialValue: row.doseUsage.value,
                      min: 1,
                      accent: AppColors.brand,
                      enabled: !isReadOnly,
                      onChanged: (val) {
                        row.doseUsage.value = val;
                      },
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 2,
                    child: CounterInput(
                      initialValue: row.installedUnits.value?.toDouble() ?? 1.0,
                      min: 1,
                      accent: AppColors.warn,
                      enabled: !isReadOnly,
                      onChanged: (val) {
                        row.installedUnits.value = val.toInt();
                      },
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    flex: 2,
                    child: CounterInput(
                      initialValue: row.freq.value,
                      min: 1,
                      enabled: !isReadOnly,
                      onChanged: (val) {
                        row.freq.value = val;
                      },
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  if (!isReadOnly)
                    SizedBox(
                      width: 30.0,
                      height: 30.0,
                      child: IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.muted,
                          size: 18.0,
                        ),
                        onPressed: () {
                          controller.supplies.remove(row);
                        },
                      ),
                    )
                  else
                    const SizedBox(width: 30.0),
                ],
              ),
              const SizedBox(height: 8.0),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      initialValue: row.areaKerja.value,
                      enabled: !isReadOnly,
                      style: const TextStyle(fontSize: 12.0),
                      decoration: const InputDecoration(
                        hintText: 'Area kerja (opsional)',
                        hintStyle: TextStyle(
                          fontSize: 11.0,
                          color: AppColors.muted,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) => row.areaKerja.value = val,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: TextFormField(
                      initialValue: row.note.value,
                      enabled: !isReadOnly,
                      style: const TextStyle(fontSize: 12.0),
                      decoration: const InputDecoration(
                        hintText: 'Catatan (opsional)',
                        hintStyle: TextStyle(
                          fontSize: 11.0,
                          color: AppColors.muted,
                        ),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 6.0,
                        ),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (val) => row.note.value = val,
                    ),
                  ),
                  const SizedBox(width: 38.0),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
