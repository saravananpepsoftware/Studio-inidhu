import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/fabric_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';
import 'add_fabric_screen.dart';
import 'fabric_swatch_screen.dart';
import 'qr_scanner_screen.dart';

/// Reusable In-house Fabric Selection component supporting QR scanning in swatches,
/// multiple fabric selections, stock validation, and unstitched salwar material measurement splits.
class FabricSelectionPane extends StatefulWidget {
  final List<SelectedFabricItem> selectedFabrics;
  final ValueChanged<List<SelectedFabricItem>> onChanged;
  final bool? liningRequired;
  final ValueChanged<bool>? onLiningChanged;

  const FabricSelectionPane({
    super.key,
    required this.selectedFabrics,
    required this.onChanged,
    this.liningRequired,
    this.onLiningChanged,
  });

  @override
  State<FabricSelectionPane> createState() => _FabricSelectionPaneState();
}

class _FabricSelectionPaneState extends State<FabricSelectionPane> {
  String _category = 'All';

  Future<void> _scanQr() async {
    final scanned = await Navigator.of(context).push<FabricModel>(
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (scanned != null && mounted) {
      _openQuantitySheet(scanned);
    }
  }

  Future<void> _openQuantitySheet(
    FabricModel fabric, {
    SelectedFabricItem? existing,
  }) async {
    final item = await showModalBottomSheet<SelectedFabricItem>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _FabricQuantitySheet(
        fabric: fabric,
        existing: existing,
      ),
    );

    if (item != null) {
      final updated = List<SelectedFabricItem>.from(widget.selectedFabrics);
      final idx = updated.indexWhere((e) => e.fabric.id == fabric.id);
      if (idx != -1) {
        updated[idx] = item;
      } else {
        updated.add(item);
      }
      widget.onChanged(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final currency = controller.billingService.currencySymbol;
    final fabrics = controller.fabricService.searchAndFilter(
      query: '',
      category: _category,
    );
    final totalMeters = widget.selectedFabrics.fold<double>(
      0,
      (s, e) => s + e.totalMeters,
    );
    final totalCost = widget.selectedFabrics.fold<double>(
      0,
      (s, e) => s + e.totalCost,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Scan QR in Swatches & Multiple 1m Skin Trial Swatches
        Row(
          children: [
            Expanded(
              child: SecondaryButton(
                label: 'Scan QR in Swatches',
                icon: Icons.qr_code_scanner_rounded,
                expand: true,
                onPressed: _scanQr,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SecondaryButton(
                label: '1m Swatches',
                icon: Icons.style_outlined,
                expand: true,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FabricSwatchScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Selected Fabrics Summary
        if (widget.selectedFabrics.isNotEmpty) ...[
          AtelierCard(
            borderColor: AppColors.crimsonRed,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Selected Fabrics (${widget.selectedFabrics.length})',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    StatusBadge.highlight(
                      '${AppFormatters.meters(totalMeters)} • ${AppFormatters.currency(totalCost, symbol: currency)}',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final item in widget.selectedFabrics) ...[
                  const Divider(height: 12),
                  Row(
                    children: [
                      FabricSwatchVisual.fromFabric(
                        item.fabric,
                        width: 44,
                        height: 44,
                        borderRadius: 10,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${item.fabric.fabricName} (${item.fabric.fabricCode})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              item.fabric.isUnstitchedSalwar &&
                                      item.topQuantityMeters > 0
                                  ? 'Material: ${item.fabric.category} • U.No: ${item.fabric.fabricCode} • Stock: ${AppFormatters.meters(item.fabric.stockQuantity)}\nTop ${AppFormatters.meters(item.topQuantityMeters)} + Bottom ${AppFormatters.meters(item.bottomQuantityMeters)} + Shawl ${AppFormatters.meters(item.additionalQuantityMeters)} = ${AppFormatters.meters(item.totalMeters)}'
                                  : 'Material: ${item.fabric.category} • U.No: ${item.fabric.fabricCode} • Stock: ${AppFormatters.meters(item.fabric.stockQuantity)}\n${AppFormatters.meters(item.totalMeters)} × ${AppFormatters.currency(item.fabric.pricePerMeter, symbol: currency)} = ${AppFormatters.currency(item.totalCost, symbol: currency)}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.mutedCharcoal,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Edit quantity',
                        onPressed: () =>
                            _openQuantitySheet(item.fabric, existing: item),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                      ),
                      IconButton(
                        tooltip: 'Remove fabric',
                        onPressed: () {
                          final updated = List<SelectedFabricItem>.from(
                            widget.selectedFabrics,
                          )..removeWhere((e) => e.fabric.id == item.fabric.id);
                          widget.onChanged(updated);
                        },
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.crimsonRed,
                        ),
                      ),
                    ],
                  ),
                ],
                if (widget.onLiningChanged != null) ...[
                  const Divider(height: 14),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    title: const Text(
                      'Lining Required? (Yes / No)',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      (widget.liningRequired ?? false)
                          ? 'Yes — Configure lining meters in Step 8 (Lining)'
                          : 'No lining needed for selected fabric',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: AppColors.subtleText,
                      ),
                    ),
                    value: widget.liningRequired ?? false,
                    activeTrackColor: AppColors.royalPurple,
                    onChanged: widget.onLiningChanged,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        // Category filter dropdown
        FabricCategoryDropdown(
          categories: const ['All', ...AppConstants.fabricCategories],
          selected: _category,
          onSelected: (cat) => setState(() => _category = cat),
        ),
        const SizedBox(height: 12),

        // Available Fabric List
        if (fabrics.isEmpty)
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'No fabrics in inventory yet',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Add an in-house fabric bolt to allocate meters to this order.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.mutedCharcoal,
                  ),
                ),
                const SizedBox(height: 12),
                SecondaryButton(
                  label: 'Add Fabric',
                  icon: Icons.add_rounded,
                  onPressed: () async {
                    final created =
                        await Navigator.of(context).push<FabricModel>(
                      MaterialPageRoute(
                        builder: (_) => const AddFabricScreen(),
                      ),
                    );
                    if (created != null && mounted) {
                      _openQuantitySheet(created);
                    }
                  },
                ),
              ],
            ),
          )
        else
          for (final f in fabrics) ...[
          Builder(
            builder: (context) {
              final existingIdx = widget.selectedFabrics
                  .indexWhere((e) => e.fabric.id == f.id);
              final isSelected = existingIdx != -1;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FabricCard(
                  fabric: f,
                  currencySymbol: currency,
                  selected: isSelected,
                  onTap: () => _openQuantitySheet(
                    f,
                    existing: isSelected
                        ? widget.selectedFabrics[existingIdx]
                        : null,
                  ),
                  trailingAction: Text(
                    isSelected
                        ? 'Selected: ${AppFormatters.meters(widget.selectedFabrics[existingIdx].totalMeters)}'
                        : 'Tap to enter meters & select',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? AppColors.crimsonRed
                          : AppColors.subtleText,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _FabricQuantitySheet extends StatefulWidget {
  final FabricModel fabric;
  final SelectedFabricItem? existing;

  const _FabricQuantitySheet({required this.fabric, this.existing});

  @override
  State<_FabricQuantitySheet> createState() => _FabricQuantitySheetState();
}

class _FabricQuantitySheetState extends State<_FabricQuantitySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _qtyCtrl;
  late final TextEditingController _topCtrl;
  late final TextEditingController _bottomCtrl;
  late final TextEditingController _addlCtrl;
  late final TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _qtyCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(e?.quantityMeters ?? 2.50),
    );
    _topCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(
        e != null && e.topQuantityMeters > 0 ? e.topQuantityMeters : 2.50,
      ),
    );
    _bottomCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(
        e != null && e.bottomQuantityMeters > 0 ? e.bottomQuantityMeters : 2.25,
      ),
    );
    _addlCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(e?.additionalQuantityMeters ?? 0),
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
  }

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _topCtrl.dispose();
    _bottomCtrl.dispose();
    _addlCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final currency = controller.billingService.currencySymbol;
    final fabric = widget.fabric;
    final isSalwar = fabric.isUnstitchedSalwar;

    final requestedTotal = isSalwar
        ? (double.tryParse(_topCtrl.text.trim()) ?? 0) +
            (double.tryParse(_bottomCtrl.text.trim()) ?? 0) +
            (double.tryParse(_addlCtrl.text.trim()) ?? 0)
        : (double.tryParse(_qtyCtrl.text.trim()) ?? 0);
    final stockCheck =
        controller.fabricService.validateStock(fabric.id, requestedTotal);
    final estCost = requestedTotal * fabric.pricePerMeter;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FabricSwatchVisual.fromFabric(fabric, width: 54, height: 54),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fabric.fabricName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${fabric.fabricCode} • ${AppFormatters.currency(fabric.pricePerMeter, symbol: currency)}/m • Stock ${AppFormatters.meters(fabric.stockQuantity)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.mutedCharcoal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
                    if (isSalwar) ...[
                      const Text(
                        '3-Piece Unstitched Salwar Measurements (Meters)',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _topCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Top Fabric (m) *',
                                suffixText: 'm',
                              ),
                              validator: (v) => AppValidators.positiveNumber(
                                v,
                                label: 'Top fabric',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _bottomCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Bottom Fabric (m) *',
                                suffixText: 'm',
                              ),
                              validator: (v) => AppValidators.positiveNumber(
                                v,
                                label: 'Bottom fabric',
                                allowZero: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _addlCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Shawl / Dupatta Piece (m)',
                          suffixText: 'm',
                        ),
                      ),
                    ] else ...[
                      TextFormField(
                        controller: _qtyCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Required Fabric Quantity (m) *',
                          suffixText: 'm',
                        ),
                        validator: (v) => AppValidators.positiveNumber(
                          v,
                          label: 'Fabric quantity',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: ActionChip(
                          avatar: const Icon(Icons.style_outlined, size: 16),
                          label: const Text('Use 1.00 m Skin Trial Swatch'),
                          onPressed: () => setState(() {
                            _qtyCtrl.text = '1.00';
                            _notesCtrl.text =
                                '1m trial swatch given for skin feel';
                          }),
                        ),
                      ),
                    ],
            const SizedBox(height: 10),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: 'Fabric Cut Notes (Optional)',
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: stockCheck.isValid
                    ? AppColors.statusConfirmedBg
                    : AppColors.crimsonSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: stockCheck.isValid
                      ? AppColors.statusConfirmed.withValues(alpha: 0.3)
                      : AppColors.crimsonRed,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    stockCheck.isValid
                        ? Icons.check_circle_outline_rounded
                        : Icons.warning_amber_rounded,
                    color: stockCheck.isValid
                        ? AppColors.statusConfirmed
                        : AppColors.crimsonRed,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      stockCheck.isValid
                          ? 'Stock verified (${AppFormatters.meters(requestedTotal)}). Cost: ${AppFormatters.currency(estCost, symbol: currency)}'
                          : 'Exceeds stock by ${AppFormatters.meters(stockCheck.shortage)}! Available: ${AppFormatters.meters(stockCheck.available)}.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: stockCheck.isValid
                            ? AppColors.charcoalBlack
                            : AppColors.crimsonRed,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: widget.existing != null
                  ? 'Update Fabric Allocation'
                  : 'Add Fabric to Order',
              icon: Icons.add_rounded,
              onPressed: stockCheck.isValid
                  ? () {
                      if (_formKey.currentState?.validate() ?? false) {
                        final top = isSalwar
                            ? (double.tryParse(_topCtrl.text.trim()) ?? 0)
                            : 0.0;
                        final bottom = isSalwar
                            ? (double.tryParse(_bottomCtrl.text.trim()) ?? 0)
                            : 0.0;
                        final addl = isSalwar
                            ? (double.tryParse(_addlCtrl.text.trim()) ?? 0)
                            : 0.0;
                        final qty = isSalwar
                            ? (top + bottom + addl)
                            : (double.tryParse(_qtyCtrl.text.trim()) ?? 0);

                        Navigator.of(context).pop(
                          SelectedFabricItem(
                            fabric: fabric,
                            quantityMeters: qty,
                            topQuantityMeters: top,
                            bottomQuantityMeters: bottom,
                            additionalQuantityMeters: addl,
                            notes: _notesCtrl.text.trim(),
                          ),
                        );
                      }
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Standalone screen wrapper for In-house Fabric Selection.
class FabricSelectionScreen extends StatefulWidget {
  final List<SelectedFabricItem> initialSelection;

  const FabricSelectionScreen({
    super.key,
    this.initialSelection = const [],
  });

  @override
  State<FabricSelectionScreen> createState() => _FabricSelectionScreenState();
}

class _FabricSelectionScreenState extends State<FabricSelectionScreen> {
  late List<SelectedFabricItem> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List.from(widget.initialSelection);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(
        title: 'Select In-House Fabrics',
        subtitle: 'Scan QR or pick bolts & enter quantities',
      ),
      body: ResponsivePageBody(
        maxWidth: 780,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: FabricSelectionPane(
                  selectedFabrics: _selected,
                  onChanged: (list) => setState(() => _selected = list),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.cardWhite,
                border: Border(top: BorderSide(color: AppColors.warmGreige)),
              ),
              child: SafeArea(
                top: false,
                child: PrimaryButton(
                  label: 'Confirm Fabrics (${_selected.length})',
                  onPressed: _selected.isEmpty
                      ? null
                      : () => Navigator.of(context).pop(_selected),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
