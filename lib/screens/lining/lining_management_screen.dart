import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../data/fabric_options.dart';
import '../../data/garment_catalog.dart';
import '../../models/garment_model.dart';
import '../../models/lining_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';

/// Lining Management component supporting Customer/In-house/None,
/// Top & Pant lining meters, Contrast Neck/Sleeve lining, and Part Billing for customer shortage.
class LiningManagementPane extends StatefulWidget {
  final LiningModel lining;
  final List<GarmentModel> garments;
  final ValueChanged<LiningModel> onChanged;

  const LiningManagementPane({
    super.key,
    required this.lining,
    required this.garments,
    required this.onChanged,
  });

  @override
  State<LiningManagementPane> createState() => _LiningManagementPaneState();
}

class _LiningManagementPaneState extends State<LiningManagementPane> {
  late TextEditingController _qtyCtrl;
  late TextEditingController _pantQtyCtrl;
  late TextEditingController _partBillMetersCtrl;
  late TextEditingController _pricePerMeterCtrl;
  late TextEditingController _contrastQtyCtrl;
  late TextEditingController _contrastPriceCtrl;
  late TextEditingController _contrastNotesCtrl;
  late TextEditingController _notesCtrl;

  double get _calculatedTopRequiredMeters {
    final topGarments =
        widget.garments.where((g) => g.category != 'Pant').toList();
    if (topGarments.isEmpty && widget.garments.isEmpty) {
      return AppConstants.defaultLiningMetersPerGarment;
    }
    var total = 0.0;
    for (final g in topGarments) {
      total += GarmentCatalog.metaFor(g.category).defaultLiningMeters * g.quantity;
    }
    return total;
  }

  double get _calculatedPantRequiredMeters {
    final pants = widget.garments.where((g) => g.category == 'Pant').toList();
    var total = 0.0;
    for (final g in pants) {
      total += GarmentCatalog.metaFor(g.category).defaultLiningMeters * g.quantity;
    }
    return total;
  }

  @override
  void initState() {
    super.initState();
    final l = widget.lining;
    final topReq = l.requiredLiningQuantity > 0
        ? l.requiredLiningQuantity
        : _calculatedTopRequiredMeters;
    final pantReq = l.requiredPantLiningQuantity > 0
        ? l.requiredPantLiningQuantity
        : _calculatedPantRequiredMeters;
    _qtyCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(
        l.liningQuantity > 0 ? l.liningQuantity : topReq,
      ),
    );
    _pantQtyCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(
        l.pantLiningQuantity > 0 ? l.pantLiningQuantity : pantReq,
      ),
    );
    _partBillMetersCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(l.partBilledLiningMeters),
    );
    _pricePerMeterCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(l.pricePerMeter),
    );
    _contrastQtyCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(
        l.contrastLiningQuantity > 0 ? l.contrastLiningQuantity : 0.5,
      ),
    );
    _contrastPriceCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(l.contrastPricePerMeter),
    );
    _contrastNotesCtrl = TextEditingController(text: l.contrastNotes);
    _notesCtrl = TextEditingController(text: l.notes);
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _pantQtyCtrl.dispose();
    _partBillMetersCtrl.dispose();
    _pricePerMeterCtrl.dispose();
    _contrastQtyCtrl.dispose();
    _contrastPriceCtrl.dispose();
    _contrastNotesCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _emit(LiningModel next) {
    final qty = double.tryParse(_qtyCtrl.text.trim()) ?? 0;
    final pantQty =
        next.pantLiningRequired ? (double.tryParse(_pantQtyCtrl.text.trim()) ?? 0) : 0.0;
    final ppm = double.tryParse(_pricePerMeterCtrl.text.trim()) ?? 120;
    final cQty = double.tryParse(_contrastQtyCtrl.text.trim()) ?? 0;
    final cPpm = double.tryParse(_contrastPriceCtrl.text.trim()) ?? 160;
    final topReq = _calculatedTopRequiredMeters;
    final pantReq = next.pantLiningRequired
        ? (_calculatedPantRequiredMeters > 0 ? _calculatedPantRequiredMeters : 1.5)
        : 0.0;
    final totalProvided = qty + pantQty;
    final totalReq = topReq + pantReq;
    final shortage = next.liningSource == LiningSource.customer
        ? (totalReq - totalProvided).clamp(0.0, 999.0)
        : 0.0;
    final partMeters = next.allowPartBilling
        ? ((double.tryParse(_partBillMetersCtrl.text.trim()) ?? 0) > 0
            ? (double.tryParse(_partBillMetersCtrl.text.trim()) ?? 0)
            : shortage)
        : 0.0;

    final updated = next.copyWith(
      liningQuantity: next.liningRequired ? qty : 0,
      requiredLiningQuantity: next.liningRequired ? topReq : 0,
      pantLiningQuantity: next.liningRequired ? pantQty : 0,
      requiredPantLiningQuantity: next.liningRequired ? pantReq : 0,
      pricePerMeter: ppm,
      partBilledLiningMeters: partMeters,
      contrastLiningQuantity:
          (next.liningRequired && next.contrastLining) ? cQty : 0,
      contrastPricePerMeter: cPpm,
      contrastNotes: _contrastNotesCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
      price: (next.liningRequired && next.liningSource == LiningSource.inHouse
              ? totalProvided * ppm
              : (next.liningRequired &&
                      next.liningSource == LiningSource.customer &&
                      next.allowPartBilling
                  ? partMeters * ppm
                  : 0.0)) +
          (next.liningRequired && next.contrastLining ? cQty * cPpm : 0.0),
    );
    widget.onChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final currency = AtelierScope.of(context).billingService.currencySymbol;
    final l = widget.lining;
    final topReq = _calculatedTopRequiredMeters;
    final pantReq = l.pantLiningRequired
        ? (_calculatedPantRequiredMeters > 0 ? _calculatedPantRequiredMeters : 1.5)
        : 0.0;
    final totalReq = topReq + pantReq;
    final providedTotal = (double.tryParse(_qtyCtrl.text.trim()) ?? 0) +
        (l.pantLiningRequired ? (double.tryParse(_pantQtyCtrl.text.trim()) ?? 0) : 0);
    final shortage = l.liningRequired && l.liningSource == LiningSource.customer
        ? (totalReq - providedTotal).clamp(0.0, 999.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Is lining required?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ChoiceTile(
                      label: 'Yes',
                      selected: l.liningRequired,
                      onTap: () => _emit(
                        l.copyWith(
                          liningRequired: true,
                          liningSource: l.liningSource == LiningSource.none
                              ? LiningSource.inHouse
                              : l.liningSource,
                          liningFabricType: l.liningFabricType.isEmpty
                              ? FabricOptions.liningFabricTypes.first
                              : l.liningFabricType,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ChoiceTile(
                      label: 'No',
                      selected: !l.liningRequired,
                      onTap: () => _emit(
                        l.copyWith(
                          liningRequired: false,
                          liningSource: LiningSource.none,
                          contrastLining: false,
                          pantLiningRequired: false,
                          allowPartBilling: false,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (l.liningRequired) ...[
          const SizedBox(height: 14),
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Has the customer given lining?',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceTile(
                        label: 'Customer Given',
                        selected: l.liningSource == LiningSource.customer,
                        onTap: () => _emit(
                          l.copyWith(liningSource: LiningSource.customer),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoiceTile(
                        label: 'In-house (Auto Calc)',
                        selected: l.liningSource == LiningSource.inHouse,
                        onTap: () {
                          _qtyCtrl.text = AppFormatters.cleanNumber(topReq);
                          _pantQtyCtrl.text = AppFormatters.cleanNumber(pantReq);
                          _emit(
                            l.copyWith(
                              liningSource: LiningSource.inHouse,
                              allowPartBilling: false,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: FabricOptions.liningFabricTypes
                          .contains(l.liningFabricType)
                      ? l.liningFabricType
                      : FabricOptions.liningFabricTypes.first,
                  decoration:
                      const InputDecoration(labelText: 'Lining Fabric Type'),
                  items: [
                    for (final t in FabricOptions.liningFabricTypes)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) {
                    if (v != null) _emit(l.copyWith(liningFabricType: v));
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {});
                          _emit(l);
                        },
                        decoration: InputDecoration(
                          labelText: l.liningSource == LiningSource.customer
                              ? 'Customer Top Lining (m)'
                              : 'Top / Garment Lining (m)',
                          helperText: 'Req: ${AppFormatters.meters(topReq)}',
                          suffixText: 'm',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _pricePerMeterCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {});
                          _emit(l);
                        },
                        decoration: InputDecoration(
                          labelText: 'Lining Price / m',
                          prefixText: '$currency ',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Pant Lining Required? (Yes / No)',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  value: l.pantLiningRequired,
                  activeTrackColor: AppColors.crimsonRed,
                  onChanged: (v) {
                    if (v && (_pantQtyCtrl.text.trim() == '0' || _pantQtyCtrl.text.isEmpty)) {
                      _pantQtyCtrl.text = AppFormatters.cleanNumber(
                        _calculatedPantRequiredMeters > 0
                            ? _calculatedPantRequiredMeters
                            : 1.5,
                      );
                    }
                    _emit(l.copyWith(pantLiningRequired: v));
                  },
                ),
                if (l.pantLiningRequired) ...[
                  TextFormField(
                    controller: _pantQtyCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) {
                      setState(() {});
                      _emit(l);
                    },
                    decoration: InputDecoration(
                      labelText: 'Pant Lining — How Many Meters?',
                      helperText: 'Est. Pant Lining: ${AppFormatters.meters(pantReq)}',
                      suffixText: 'm',
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (shortage > 0.001) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.crimsonSoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.crimsonRed),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Customer Lining Shortage — Part Billing Available',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.crimsonRed,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Required: ${AppFormatters.meters(totalReq)} • Given: ${AppFormatters.meters(providedTotal)} • Shortage: ${AppFormatters.meters(shortage)}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text(
                            'Part-Bill Remaining ${AppFormatters.meters(shortage)} In-House Lining',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          value: l.allowPartBilling,
                          activeTrackColor: AppColors.crimsonRed,
                          onChanged: (v) {
                            if (v) {
                              _partBillMetersCtrl.text =
                                  AppFormatters.cleanNumber(shortage);
                            }
                            _emit(l.copyWith(allowPartBilling: v));
                          },
                        ),
                        if (l.allowPartBilling)
                          TextFormField(
                            controller: _partBillMetersCtrl,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => _emit(l),
                            decoration: const InputDecoration(
                              labelText: 'Part-Billed Lining Meters',
                              suffixText: 'm',
                              isDense: true,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  onChanged: (_) => _emit(l),
                  decoration: const InputDecoration(
                    labelText: 'Lining Notes',
                    hintText: 'Pre-wash lining, bodice-only lining...',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Separate contrast lining for neck or sleeves?',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceTile(
                        label: 'Yes',
                        selected: l.contrastLining,
                        onTap: () => _emit(
                          l.copyWith(
                            contrastLining: true,
                            contrastLiningType: l.contrastLiningType.isEmpty
                                ? FabricOptions.contrastLiningTypes.first
                                : l.contrastLiningType,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ChoiceTile(
                        label: 'No',
                        selected: !l.contrastLining,
                        onTap: () => _emit(l.copyWith(contrastLining: false)),
                      ),
                    ),
                  ],
                ),
                if (l.contrastLining) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: FabricOptions.contrastLiningTypes
                            .contains(l.contrastLiningType)
                        ? l.contrastLiningType
                        : FabricOptions.contrastLiningTypes.first,
                    decoration: const InputDecoration(
                      labelText: 'Contrast Lining Type',
                    ),
                    items: [
                      for (final t in FabricOptions.contrastLiningTypes)
                        DropdownMenuItem(value: t, child: Text(t)),
                    ],
                    onChanged: (v) {
                      if (v != null) _emit(l.copyWith(contrastLiningType: v));
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _contrastQtyCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => _emit(l),
                          decoration: const InputDecoration(
                            labelText: 'Contrast Qty (m)',
                            suffixText: 'm',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: _contrastPriceCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => _emit(l),
                          decoration: InputDecoration(
                            labelText: 'Price / Meter',
                            prefixText: '$currency ',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _contrastNotesCtrl,
                    onChanged: (_) => _emit(l),
                    decoration: const InputDecoration(
                      labelText: 'Contrast Neck / Sleeve Notes',
                      hintText: 'Neck facing, cuff piping...',
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.crimsonRed : AppColors.softSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.crimsonRed : AppColors.warmGreige,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.charcoalBlack,
          ),
        ),
      ),
    );
  }
}

/// Standalone screen wrapper for Lining Management.
class LiningManagementScreen extends StatelessWidget {
  final LiningModel initialLining;
  final List<GarmentModel> garments;
  final ValueChanged<LiningModel> onSave;

  const LiningManagementScreen({
    super.key,
    required this.initialLining,
    required this.garments,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(title: 'Lining Management'),
      body: ResponsivePageBody(
        maxWidth: 740,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: LiningManagementPane(
            lining: initialLining,
            garments: garments,
            onChanged: onSave,
          ),
        ),
      ),
    );
  }
}
