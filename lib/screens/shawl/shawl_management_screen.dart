import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../data/fabric_options.dart';
import '../../models/shawl_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/secondary_button.dart';

/// Shawl Management component covering Yes/No, fabric selection, separate Shawl photo,
/// quantity, price, notes, and In-house vs Delivered to Customer tracking.
class ShawlManagementPane extends StatefulWidget {
  final ShawlModel shawl;
  final ValueChanged<ShawlModel> onChanged;

  const ShawlManagementPane({
    super.key,
    required this.shawl,
    required this.onChanged,
  });

  @override
  State<ShawlManagementPane> createState() => _ShawlManagementPaneState();
}

class _ShawlManagementPaneState extends State<ShawlManagementPane> {
  late TextEditingController _fabricCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _notesCtrl;

  @override
  void initState() {
    super.initState();
    final s = widget.shawl;
    _fabricCtrl = TextEditingController(
      text: s.shawlFabric.isEmpty ? 'Matching Scalloped Organza' : s.shawlFabric,
    );
    _priceCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(s.shawlPrice > 0 ? s.shawlPrice : 1200),
    );
    _notesCtrl = TextEditingController(text: s.notes);
  }

  @override
  void dispose() {
    _fabricCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _emit(ShawlModel next) {
    widget.onChanged(
      next.copyWith(
        shawlFabric: _fabricCtrl.text.trim(),
        shawlPrice:
            next.shawlIncluded ? (double.tryParse(_priceCtrl.text.trim()) ?? 0) : 0,
        notes: _notesCtrl.text.trim(),
      ),
    );
  }

  Future<void> _pickShawlPhoto() async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Shawl Fabric Photo',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.95,
                  children: [
                    for (final preset in SampleFabricPhotoPreset.presets)
                      InkWell(
                        onTap: () => Navigator.of(ctx).pop(preset.key),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.softSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.warmGreige),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: FabricSwatchVisual(
                                  primaryColor: preset.primary,
                                  accentColor: preset.accent,
                                  patternType: preset.pattern,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                preset.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null) {
      _emit(widget.shawl.copyWith(shawlPhoto: chosen));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = AtelierScope.of(context).billingService.currencySymbol;
    final s = widget.shawl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtelierCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Is a shawl included in this order?',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _ShawlOptionButton(
                      label: 'Yes',
                      selected: s.shawlIncluded,
                      onTap: () => _emit(
                        s.copyWith(
                          shawlIncluded: true,
                          shawlFabricType: s.shawlFabricType.isEmpty
                              ? FabricOptions.shawlFabricTypes.first
                              : s.shawlFabricType,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ShawlOptionButton(
                      label: 'No',
                      selected: !s.shawlIncluded,
                      onTap: () => _emit(s.copyWith(shawlIncluded: false)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (s.shawlIncluded) ...[
          const SizedBox(height: 14),
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Shawl Details & Photo',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                if (s.shawlPhoto.isNotEmpty)
                  Row(
                    children: [
                      CustomerFabricPhotoVisual(
                        imageKey: s.shawlPhoto,
                        width: 66,
                        height: 66,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Wrap(
                          spacing: 8,
                          children: [
                            SecondaryButton(
                              label: 'Replace Photo',
                              height: 36,
                              onPressed: _pickShawlPhoto,
                            ),
                            SecondaryButton(
                              label: 'Remove',
                              height: 36,
                              foregroundColor: AppColors.crimsonRed,
                              onPressed: () =>
                                  _emit(s.copyWith(shawlPhoto: '')),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  SecondaryButton(
                    label: 'Add Shawl Fabric Photo',
                    icon: Icons.add_a_photo_outlined,
                    expand: true,
                    onPressed: _pickShawlPhoto,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fabricCtrl,
                  onChanged: (_) => _emit(s),
                  decoration: const InputDecoration(
                    labelText: 'Shawl Fabric Selection',
                    hintText: 'e.g. Ivory Tissue Organza Dupatta',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: FabricOptions.shawlFabricTypes
                          .contains(s.shawlFabricType)
                      ? s.shawlFabricType
                      : FabricOptions.shawlFabricTypes.first,
                  decoration:
                      const InputDecoration(labelText: 'Shawl Fabric Type'),
                  items: [
                    for (final t in FabricOptions.shawlFabricTypes)
                      DropdownMenuItem(value: t, child: Text(t)),
                  ],
                  onChanged: (v) {
                    if (v != null) _emit(s.copyWith(shawlFabricType: v));
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Shawl Quantity',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.mutedCharcoal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              IconButton.outlined(
                                onPressed: s.shawlQuantity > 1
                                    ? () => _emit(
                                          s.copyWith(
                                            shawlQuantity: s.shawlQuantity - 1,
                                          ),
                                        )
                                    : null,
                                icon: const Icon(Icons.remove_rounded, size: 18),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                child: Text(
                                  '${s.shawlQuantity}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton.outlined(
                                onPressed: () => _emit(
                                  s.copyWith(shawlQuantity: s.shawlQuantity + 1),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 18),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _emit(s),
                        decoration: InputDecoration(
                          labelText: 'Shawl Price',
                          prefixText: '$currency ',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  onChanged: (_) => _emit(s),
                  decoration: const InputDecoration(
                    labelText: 'Shawl Notes',
                    hintText: 'Tassels, lace edging, picot finishing...',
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
                  'Is the shawl held in-house or delivered to the customer?',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _ShawlOptionButton(
                        label: 'In-house',
                        selected:
                            s.deliveryStatus == ShawlDeliveryStatus.inHouse,
                        onTap: () => _emit(
                          s.copyWith(
                            deliveryStatus: ShawlDeliveryStatus.inHouse,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ShawlOptionButton(
                        label: 'Delivered to Customer',
                        selected: s.deliveryStatus ==
                            ShawlDeliveryStatus.deliveredToCustomer,
                        onTap: () => _emit(
                          s.copyWith(
                            deliveryStatus:
                                ShawlDeliveryStatus.deliveredToCustomer,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ShawlOptionButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ShawlOptionButton({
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
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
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

/// Standalone screen wrapper for Shawl Management.
class ShawlManagementScreen extends StatelessWidget {
  final ShawlModel initialShawl;
  final ValueChanged<ShawlModel> onSave;

  const ShawlManagementScreen({
    super.key,
    required this.initialShawl,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(title: 'Shawl Management'),
      body: ResponsivePageBody(
        maxWidth: 740,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ShawlManagementPane(
            shawl: initialShawl,
            onChanged: onSave,
          ),
        ),
      ),
    );
  }
}
