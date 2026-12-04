import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../data/garment_catalog.dart';
import '../../models/garment_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';

/// Manual hard-copy style input bar (no digital style display gallery) with
/// separate Garment Type Price & Style Price, fabric compliance check, and excess return toggle.
class StyleEntryPane extends StatefulWidget {
  final String activeCategory;
  final List<GarmentModel> garments;
  final double initialAvailableFabric;
  final double additionalFabricReceived;
  final bool returnExcessToCustomer;
  final ValueChanged<List<GarmentModel>> onGarmentsChanged;
  final ValueChanged<double> onAdditionalFabricChanged;
  final ValueChanged<bool>? onReturnExcessChanged;
  final VoidCallback? onSelectAnotherFabric;
  final ValueChanged<String>? onActiveCategoryChanged;
  final String? initialNeckNote;
  final String? initialSleeveNote;
  final String? initialPantType;

  const StyleEntryPane({
    super.key,
    required this.activeCategory,
    required this.garments,
    required this.initialAvailableFabric,
    required this.additionalFabricReceived,
    this.returnExcessToCustomer = false,
    required this.onGarmentsChanged,
    required this.onAdditionalFabricChanged,
    this.onReturnExcessChanged,
    this.onSelectAnotherFabric,
    this.onActiveCategoryChanged,
    this.initialNeckNote,
    this.initialSleeveNote,
    this.initialPantType,
  });

  @override
  State<StyleEntryPane> createState() => StyleEntryPaneState();
}

class StyleEntryPaneState extends State<StyleEntryPane> {
  final _formKey = GlobalKey<FormState>();
  late String _category;
  late TextEditingController _styleNameCtrl;
  late TextEditingController _styleNumCtrl;
  late TextEditingController _descCtrl;
  late TextEditingController _fabricReqCtrl;
  late TextEditingController _typePriceCtrl;
  late TextEditingController _stylePriceCtrl;
  late TextEditingController _neckCtrl;
  late TextEditingController _sleeveCtrl;
  late TextEditingController _pantTypeCtrl;
  late TextEditingController _notesCtrl;
  int _qty = 1;
  String? _editingGarmentId;

  @override
  void initState() {
    super.initState();
    _category = widget.activeCategory;
    final meta = GarmentCatalog.metaFor(_category);
    _styleNameCtrl = TextEditingController();
    _styleNumCtrl = TextEditingController(text: '${meta.styleCodePrefix}-01');
    _descCtrl = TextEditingController();
    _fabricReqCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(meta.defaultFabricMeters),
    );
    _typePriceCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(meta.defaultTypePrice),
    );
    _stylePriceCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(meta.defaultStylePrice),
    );
    _neckCtrl = TextEditingController(text: widget.initialNeckNote ?? '');
    _sleeveCtrl = TextEditingController(text: widget.initialSleeveNote ?? '');
    _pantTypeCtrl = TextEditingController(text: widget.initialPantType ?? '');
    _notesCtrl = TextEditingController();
  }

  @override
  void didUpdateWidget(covariant StyleEntryPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeCategory != widget.activeCategory &&
        _editingGarmentId == null) {
      _applyCategoryDefaults(widget.activeCategory);
    }
  }

  void _applyCategoryDefaults(String cat) {
    final meta = GarmentCatalog.metaFor(cat);
    _category = cat;
    _styleNumCtrl.text = '${meta.styleCodePrefix}-01';
    _fabricReqCtrl.text = AppFormatters.cleanNumber(meta.defaultFabricMeters);
    _typePriceCtrl.text = AppFormatters.cleanNumber(meta.defaultTypePrice);
    _stylePriceCtrl.text = AppFormatters.cleanNumber(meta.defaultStylePrice);
  }

  @override
  void dispose() {
    _styleNameCtrl.dispose();
    _styleNumCtrl.dispose();
    _descCtrl.dispose();
    _fabricReqCtrl.dispose();
    _typePriceCtrl.dispose();
    _stylePriceCtrl.dispose();
    _neckCtrl.dispose();
    _sleeveCtrl.dispose();
    _pantTypeCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _saveGarmentItem() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final garment = GarmentModel(
      id: _editingGarmentId ?? 'g_${DateTime.now().microsecondsSinceEpoch}',
      category: _category,
      styleName: _styleNameCtrl.text.trim(),
      styleNumber: _styleNumCtrl.text.trim().toUpperCase(),
      styleDescription: _descCtrl.text.trim(),
      quantity: _qty,
      fabricRequired: double.parse(_fabricReqCtrl.text.trim()),
      garmentTypePrice: double.tryParse(_typePriceCtrl.text.trim()) ?? 0,
      price: double.parse(_stylePriceCtrl.text.trim()),
      neckNote: _neckCtrl.text.trim(),
      sleeveNote: _sleeveCtrl.text.trim(),
      pantType: _pantTypeCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
    );

    final updated = List<GarmentModel>.from(widget.garments);
    if (_editingGarmentId != null) {
      final idx = updated.indexWhere((g) => g.id == _editingGarmentId);
      if (idx != -1) {
        updated[idx] = garment;
      }
    } else {
      updated.add(garment);
    }

    widget.onGarmentsChanged(updated);

    setState(() {
      _editingGarmentId = null;
      _styleNameCtrl.clear();
      _descCtrl.clear();
      _neckCtrl.clear();
      _sleeveCtrl.clear();
      _pantTypeCtrl.clear();
      _notesCtrl.clear();
      _qty = 1;
      _applyCategoryDefaults(_category);
    });
  }

  /// Captures the currently filled style form into garments if the user taps Save
  /// without first pressing "+ Add Garment to Order".
  List<GarmentModel> captureUnsavedIfNeeded() {
    if (widget.garments.isNotEmpty) return widget.garments;
    final reqMeters = double.tryParse(_fabricReqCtrl.text.trim()) ?? 0;
    final typePrice = double.tryParse(_typePriceCtrl.text.trim()) ?? 0;
    final stylePrice = double.tryParse(_stylePriceCtrl.text.trim()) ?? 0;
    final styleName = _styleNameCtrl.text.trim().isEmpty
        ? 'Custom $_category'
        : _styleNameCtrl.text.trim();
    final styleNum = _styleNumCtrl.text.trim().isEmpty
        ? '${GarmentCatalog.metaFor(_category).styleCodePrefix}-01'
        : _styleNumCtrl.text.trim().toUpperCase();
    final item = GarmentModel(
      id: 'g_${DateTime.now().microsecondsSinceEpoch}',
      category: _category,
      styleName: styleName,
      styleNumber: styleNum,
      styleDescription: _descCtrl.text.trim(),
      quantity: _qty,
      fabricRequired: reqMeters,
      garmentTypePrice: typePrice,
      price: stylePrice,
      neckNote: _neckCtrl.text.trim(),
      sleeveNote: _sleeveCtrl.text.trim(),
      pantType: _pantTypeCtrl.text.trim(),
      notes: _notesCtrl.text.trim(),
    );
    final updated = [item];
    widget.onGarmentsChanged(updated);
    return updated;
  }

  void _loadForEditing(GarmentModel g) {
    setState(() {
      _editingGarmentId = g.id;
      _category = g.category;
      _styleNameCtrl.text = g.styleName;
      _styleNumCtrl.text = g.styleNumber;
      _descCtrl.text = g.styleDescription;
      _fabricReqCtrl.text = AppFormatters.cleanNumber(g.fabricRequired);
      _typePriceCtrl.text = AppFormatters.cleanNumber(g.garmentTypePrice);
      _stylePriceCtrl.text = AppFormatters.cleanNumber(g.price);
      _neckCtrl.text = g.neckNote;
      _sleeveCtrl.text = g.sleeveNote;
      _pantTypeCtrl.text = g.pantType;
      _notesCtrl.text = g.notes;
      _qty = g.quantity;
    });
  }

  Future<void> _showAddExtraFabricDialog(double currentShortage) async {
    final result = await SingleValueInputDialog.show(
      context,
      title: 'Record Additional Fabric',
      labelText: 'Extra Fabric Received (m)',
      initialValue:
          currentShortage > 0 ? currentShortage.toStringAsFixed(2) : '1.00',
      suffixText: 'm',
      confirmLabel: 'Add Fabric',
      validator: (v) =>
          AppValidators.positiveNumber(v, label: 'Additional meters'),
    );

    if (result != null) {
      final extra = double.tryParse(result) ?? 0;
      widget.onAdditionalFabricChanged(widget.additionalFabricReceived + extra);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = AtelierScope.of(context).billingService.currencySymbol;
    final totalAvailable =
        widget.initialAvailableFabric + widget.additionalFabricReceived;
    final totalConsumed = widget.garments.fold<double>(
      0,
      (s, g) => s + g.totalFabricRequired,
    );
    final remaining = (totalAvailable - totalConsumed).clamp(0.0, 9999.0);
    final shortage = (totalConsumed - totalAvailable).clamp(0.0, 9999.0);
    final isSufficient = shortage <= 0.001;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Live Fabric Consumption Banner (Shortage vs Excess Return Check)
        AtelierCard(
          backgroundColor: isSufficient
              ? AppColors.statusConfirmedBg
              : AppColors.crimsonSoft,
          borderColor: isSufficient
              ? AppColors.statusConfirmed.withValues(alpha: 0.35)
              : AppColors.crimsonRed,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    isSufficient
                        ? Icons.check_circle_outline_rounded
                        : Icons.warning_amber_rounded,
                    color: isSufficient
                        ? AppColors.statusConfirmed
                        : AppColors.crimsonRed,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isSufficient
                          ? 'Fabric quantity available.'
                          : 'Insufficient fabric quantity for the selected style.',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: isSufficient
                            ? AppColors.charcoalBlack
                            : AppColors.crimsonRed,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  Text(
                    'Required Fabric: ${AppFormatters.meters(totalConsumed)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Available Fabric: ${AppFormatters.meters(totalAvailable)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isSufficient)
                    Text(
                      'Excess Remaining: ${AppFormatters.meters(remaining)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.statusConfirmed,
                      ),
                    )
                  else
                    Text(
                      'Shortage: ${AppFormatters.meters(shortage)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.crimsonRed,
                      ),
                    ),
                ],
              ),
              if (isSufficient &&
                  remaining > 0.25 &&
                  widget.garments.isNotEmpty &&
                  widget.onReturnExcessChanged != null) ...[
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(
                    'Return Excess ${AppFormatters.meters(remaining)} Fabric to Customer',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  value: widget.returnExcessToCustomer,
                  activeTrackColor: AppColors.statusConfirmed,
                  onChanged: widget.onReturnExcessChanged,
                ),
              ],
              if (!isSufficient) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (widget.garments.isNotEmpty)
                      SecondaryButton(
                        label: 'Change Style',
                        icon: Icons.edit_outlined,
                        height: 36,
                        onPressed: () => _loadForEditing(widget.garments.last),
                      ),
                    if (widget.garments.any((g) => g.quantity > 1))
                      SecondaryButton(
                        label: 'Reduce Quantity',
                        icon: Icons.remove_circle_outline_rounded,
                        height: 36,
                        onPressed: () {
                          final updated =
                              List<GarmentModel>.from(widget.garments);
                          final idx =
                              updated.lastIndexWhere((g) => g.quantity > 1);
                          if (idx != -1) {
                            updated[idx] = updated[idx].copyWith(
                              quantity: updated[idx].quantity - 1,
                            );
                            widget.onGarmentsChanged(updated);
                          }
                        },
                      ),
                    SecondaryButton(
                      label: 'Add Additional Fabric',
                      icon: Icons.add_box_outlined,
                      height: 36,
                      onPressed: () => _showAddExtraFabricDialog(shortage),
                    ),
                    if (widget.onSelectAnotherFabric != null)
                      SecondaryButton(
                        label: 'Select Another Fabric',
                        icon: Icons.layers_outlined,
                        height: 36,
                        onPressed: widget.onSelectAnotherFabric,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Added Garments List
        if (widget.garments.isNotEmpty) ...[
          const Text(
            'Added Garments in Order',
            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          for (final g in widget.garments) ...[
            AtelierCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  GarmentIllustration(category: g.category, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            StatusBadge.neutral('${g.quantity}× ${g.category}'),
                            Text(
                              g.styleNumber,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.subtleText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          g.styleName,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Fabric: ${AppFormatters.meters(g.totalFabricRequired)} • Type ${AppFormatters.currency(g.totalTypePrice, symbol: currency)} + Style ${AppFormatters.currency(g.totalStylePrice, symbol: currency)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.mutedCharcoal,
                          ),
                        ),
                        if (g.neckNote.isNotEmpty ||
                            g.sleeveNote.isNotEmpty ||
                            g.pantType.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              [
                                if (g.neckNote.isNotEmpty) 'Neck: ${g.neckNote}',
                                if (g.sleeveNote.isNotEmpty)
                                  'Sleeve: ${g.sleeveNote}',
                                if (g.pantType.isNotEmpty)
                                  'Pant: ${g.pantType}',
                              ].join(' • '),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.royalPurple,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit garment',
                    onPressed: () => _loadForEditing(g),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                  ),
                  IconButton(
                    tooltip: 'Remove garment',
                    onPressed: () {
                      final updated = List<GarmentModel>.from(widget.garments)
                        ..removeWhere((item) => item.id == g.id);
                      widget.onGarmentsChanged(updated);
                    },
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: AppColors.crimsonRed,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 8),
        ],

        // Hard-Copy Physical Catalogue Style Input Bar
        AtelierCard(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _editingGarmentId != null
                            ? 'Edit Hard-Copy Style'
                            : 'Style Input Bar (Hard-Copy Catalogue)',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (_editingGarmentId != null)
                      TextButton(
                        onPressed: () => setState(() {
                          _editingGarmentId = null;
                          _styleNameCtrl.clear();
                        }),
                        child: const Text('Cancel Edit'),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Enter style name, hard-copy reference, meters required, type price, and style price.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.subtleText),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Top Style / Garment Type',
                  ),
                  items: [
                    for (final cat in AppConstants.garmentCategories)
                      DropdownMenuItem(value: cat, child: Text(cat)),
                  ],
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _applyCategoryDefaults(v));
                      widget.onActiveCategoryChanged?.call(v);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _neckCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Neck Design',
                          hintText: 'Boat, Keyhole, V-neck',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _sleeveCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Sleeve Style',
                          hintText: 'Elbow, 3/4 Puff, Full',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pantTypeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Pant Type',
                    hintText: 'Straight, Cigarette, Palazzo, Salwar',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        controller: _styleNameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Style Name *',
                          hintText: 'e.g. Atract / A-Line Slit',
                        ),
                        validator: (v) => AppValidators.requiredText(
                          v,
                          fieldName: 'Style name',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _styleNumCtrl,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Style No. *',
                        ),
                        validator: (v) => AppValidators.requiredText(
                          v,
                          fieldName: 'Style number',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Style Description / Hard Copy Notes',
                    hintText: 'Neckline, sleeve finish, pocket details...',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fabricReqCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Meters Required per Piece (m) *',
                    suffixText: 'm',
                  ),
                  validator: (v) => AppValidators.positiveNumber(
                    v,
                    label: 'Meters required',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _typePriceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Garment Type Price *',
                          prefixText: '$currency ',
                        ),
                        validator: (v) => AppValidators.positiveNumber(
                          v,
                          label: 'Type price',
                          allowZero: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _stylePriceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Style Price *',
                          prefixText: '$currency ',
                        ),
                        validator: (v) => AppValidators.positiveNumber(
                          v,
                          label: 'Style price',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Garment Quantity',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed:
                          _qty > 1 ? () => setState(() => _qty--) : null,
                      icon: const Icon(Icons.remove_rounded, size: 18),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        '$_qty',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton.outlined(
                      onPressed: () => setState(() => _qty++),
                      icon: const Icon(Icons.add_rounded, size: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Style Notes (Optional)',
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: _editingGarmentId != null
                      ? 'Update Garment Style'
                      : 'Add Garment to Order',
                  icon: Icons.add_rounded,
                  onPressed: _saveGarmentItem,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Standalone screen wrapper for Style Entry.
class StyleEntryScreen extends StatefulWidget {
  final String category;
  final double availableFabric;

  const StyleEntryScreen({
    super.key,
    required this.category,
    this.availableFabric = 5.0,
  });

  @override
  State<StyleEntryScreen> createState() => _StyleEntryScreenState();
}

class _StyleEntryScreenState extends State<StyleEntryScreen> {
  List<GarmentModel> _garments = [];
  double _extra = 0;
  bool _returnExcess = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Style Input Bar',
        subtitle: '${widget.category} • Hard-Copy Catalogue',
      ),
      body: ResponsivePageBody(
        maxWidth: 760,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: StyleEntryPane(
            activeCategory: widget.category,
            garments: _garments,
            initialAvailableFabric: widget.availableFabric,
            additionalFabricReceived: _extra,
            returnExcessToCustomer: _returnExcess,
            onGarmentsChanged: (list) => setState(() => _garments = list),
            onAdditionalFabricChanged: (val) => setState(() => _extra = val),
            onReturnExcessChanged: (val) => setState(() => _returnExcess = val),
          ),
        ),
      ),
    );
  }
}
