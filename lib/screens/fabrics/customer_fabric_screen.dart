import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_fabric_model.dart';
import '../../models/customer_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';

/// Own Fabric workflow supporting separate Top, Bottom (Pant), and Shawl fabric photos,
/// meters measurement, Top & Pant lining availability, and Neck/Sleeve/Pant/Tailor notes.
class CustomerFabricPane extends StatefulWidget {
  final String customerId;
  final CustomerFabricModel? initialFabric;
  final ValueChanged<CustomerFabricModel> onChanged;
  final GlobalKey<FormState>? formKey;

  const CustomerFabricPane({
    super.key,
    required this.customerId,
    required this.onChanged,
    this.initialFabric,
    this.formKey,
  });

  @override
  State<CustomerFabricPane> createState() => _CustomerFabricPaneState();
}

class _CustomerFabricPaneState extends State<CustomerFabricPane> {
  late final TextEditingController _descCtrl;
  late final TextEditingController _typeCtrl;
  late final TextEditingController _topLengthCtrl;
  late final TextEditingController _topWidthCtrl;
  late final TextEditingController _bottomLengthCtrl;
  late final TextEditingController _bottomWidthCtrl;
  late final TextEditingController _shawlLengthCtrl;
  late final TextEditingController _shawlWidthCtrl;
  late final TextEditingController _liningQtyCtrl;
  late final TextEditingController _pantLiningQtyCtrl;
  late final TextEditingController _neckCtrl;
  late final TextEditingController _sleeveCtrl;
  late final TextEditingController _pantTypeCtrl;
  late final TextEditingController _styleNoteCtrl;
  late final TextEditingController _forTailorCtrl;
  late final TextEditingController _notesCtrl;

  String _topImg = '';
  String _bottomImg = '';
  String _shawlImg = '';
  bool _liningAvailable = false;
  bool _pantLiningAvailable = false;

  @override
  void initState() {
    super.initState();
    final f = widget.initialFabric;
    _topImg = f?.topFabricImage ?? '';
    _bottomImg = f?.bottomFabricImage ?? '';
    _shawlImg = f?.shawlFabricImage ?? '';
    _liningAvailable = f?.liningAvailable ?? false;
    _pantLiningAvailable = f?.pantLiningAvailable ?? false;

    _descCtrl = TextEditingController(text: f?.fabricDescription ?? '');
    _typeCtrl = TextEditingController(text: f?.fabricType ?? 'Cotton Silk');
    _topLengthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.topLength ?? 2.50),
    );
    _topWidthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.topWidth ?? 44),
    );
    _bottomLengthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.bottomLength ?? 2.00),
    );
    _bottomWidthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.bottomWidth ?? 44),
    );
    _shawlLengthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.shawlLength ?? 0),
    );
    _shawlWidthCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.shawlWidth ?? 44),
    );
    _liningQtyCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.liningQuantity ?? 0),
    );
    _pantLiningQtyCtrl = TextEditingController(
      text: AppFormatters.cleanNumber(f?.pantLiningQuantity ?? 0),
    );
    _neckCtrl = TextEditingController(text: f?.neckDesign ?? '');
    _sleeveCtrl = TextEditingController(text: f?.sleeveDesign ?? '');
    _pantTypeCtrl = TextEditingController(text: f?.pantType ?? '');
    _styleNoteCtrl = TextEditingController(text: f?.styleNote ?? '');
    _forTailorCtrl = TextEditingController(text: f?.forTailorNotes ?? '');
    _notesCtrl = TextEditingController(text: f?.notes ?? '');
  }

  @override
  void dispose() {
    _descCtrl.dispose();
    _typeCtrl.dispose();
    _topLengthCtrl.dispose();
    _topWidthCtrl.dispose();
    _bottomLengthCtrl.dispose();
    _bottomWidthCtrl.dispose();
    _shawlLengthCtrl.dispose();
    _shawlWidthCtrl.dispose();
    _liningQtyCtrl.dispose();
    _pantLiningQtyCtrl.dispose();
    _neckCtrl.dispose();
    _sleeveCtrl.dispose();
    _pantTypeCtrl.dispose();
    _styleNoteCtrl.dispose();
    _forTailorCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _emitUpdate() {
    widget.onChanged(
      CustomerFabricModel(
        id: widget.initialFabric?.id ??
            'cf_${DateTime.now().microsecondsSinceEpoch}',
        customerId: widget.customerId,
        topFabricImage: _topImg,
        bottomFabricImage: _bottomImg,
        shawlFabricImage: _shawlImg,
        fabricDescription: _descCtrl.text.trim().isEmpty
            ? 'Customer Supplied Fabric'
            : _descCtrl.text.trim(),
        fabricType: _typeCtrl.text.trim().isEmpty
            ? 'Cotton Silk'
            : _typeCtrl.text.trim(),
        topLength: double.tryParse(_topLengthCtrl.text.trim()) ?? 0,
        topWidth: double.tryParse(_topWidthCtrl.text.trim()) ?? 44,
        bottomLength: double.tryParse(_bottomLengthCtrl.text.trim()) ?? 0,
        bottomWidth: double.tryParse(_bottomWidthCtrl.text.trim()) ?? 44,
        shawlLength: double.tryParse(_shawlLengthCtrl.text.trim()) ?? 0,
        shawlWidth: double.tryParse(_shawlWidthCtrl.text.trim()) ?? 44,
        liningAvailable: _liningAvailable,
        liningQuantity: _liningAvailable
            ? (double.tryParse(_liningQtyCtrl.text.trim()) ?? 0)
            : 0,
        pantLiningAvailable: _pantLiningAvailable,
        pantLiningQuantity: _pantLiningAvailable
            ? (double.tryParse(_pantLiningQtyCtrl.text.trim()) ?? 0)
            : 0,
        neckDesign: _neckCtrl.text.trim(),
        sleeveDesign: _sleeveCtrl.text.trim(),
        pantType: _pantTypeCtrl.text.trim(),
        styleNote: _styleNoteCtrl.text.trim(),
        forTailorNotes: _forTailorCtrl.text.trim(),
        notes: _notesCtrl.text.trim(),
        recordedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _pickSimulatedPhoto(String slot, String sourceLabel) async {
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
                Text(
                  '$sourceLabel • $slot Fabric Photo',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose a fabric swatch photo to punch onto the order spec:',
                  style: TextStyle(fontSize: 12.5, color: AppColors.subtleText),
                ),
                const SizedBox(height: 14),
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
      setState(() {
        if (slot == 'Top') _topImg = chosen;
        if (slot == 'Bottom') _bottomImg = chosen;
        if (slot == 'Shawl') _shawlImg = chosen;
      });
      _emitUpdate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalMeters = (double.tryParse(_topLengthCtrl.text.trim()) ?? 0) +
        (double.tryParse(_bottomLengthCtrl.text.trim()) ?? 0) +
        (double.tryParse(_shawlLengthCtrl.text.trim()) ?? 0);

    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Own Fabric Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  onChanged: (_) => _emitUpdate(),
                  decoration: const InputDecoration(
                    labelText: 'Fabric Name / Description *',
                    hintText: 'e.g. Purple Kanjivaram Silk + Contrast',
                  ),
                  validator: (v) => AppValidators.requiredText(
                    v,
                    fieldName: 'Fabric description',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _typeCtrl,
                  onChanged: (_) => _emitUpdate(),
                  decoration: const InputDecoration(
                    labelText: 'Fabric Type',
                    hintText: 'e.g. Pure Silk, Linen, Handloom Cotton',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Separate Photo Uploads for Top, Bottom & Shawl
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Separate Fabric Photos (Punched in Final Order)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Take separate photos for Top, Bottom (Pant), and Shawl.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.subtleText),
                ),
                const SizedBox(height: 14),
                _PhotoUploadTile(
                  title: 'Top Fabric Photo',
                  imageKey: _topImg,
                  onCamera: () => _pickSimulatedPhoto('Top', 'Camera'),
                  onGallery: () => _pickSimulatedPhoto('Top', 'Gallery'),
                  onRemove: () {
                    setState(() => _topImg = '');
                    _emitUpdate();
                  },
                ),
                const SizedBox(height: 12),
                _PhotoUploadTile(
                  title: 'Bottom (Pant) Fabric Photo',
                  imageKey: _bottomImg,
                  onCamera: () => _pickSimulatedPhoto('Bottom', 'Camera'),
                  onGallery: () => _pickSimulatedPhoto('Bottom', 'Gallery'),
                  onRemove: () {
                    setState(() => _bottomImg = '');
                    _emitUpdate();
                  },
                ),
                const SizedBox(height: 12),
                _PhotoUploadTile(
                  title: 'Shawl Fabric Photo (If Included)',
                  imageKey: _shawlImg,
                  onCamera: () => _pickSimulatedPhoto('Shawl', 'Camera'),
                  onGallery: () => _pickSimulatedPhoto('Shawl', 'Gallery'),
                  onRemove: () {
                    setState(() => _shawlImg = '');
                    _emitUpdate();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Meters Measurement
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Meters Measurement (Top • Pant • Shawl)',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      'Total: ${AppFormatters.meters(totalMeters)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.crimsonRed,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _topLengthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {});
                          _emitUpdate();
                        },
                        decoration: const InputDecoration(
                          labelText: 'Top Length (m) *',
                          suffixText: 'm',
                        ),
                        validator: (v) => AppValidators.positiveNumber(
                          v,
                          label: 'Top length',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _topWidthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _emitUpdate(),
                        decoration: const InputDecoration(
                          labelText: 'Top Width (in)',
                          suffixText: 'in',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _bottomLengthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {});
                          _emitUpdate();
                        },
                        decoration: const InputDecoration(
                          labelText: 'Bottom / Pant (m)',
                          suffixText: 'm',
                        ),
                        validator: (v) => AppValidators.positiveNumber(
                          v,
                          label: 'Bottom length',
                          allowZero: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _bottomWidthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _emitUpdate(),
                        decoration: const InputDecoration(
                          labelText: 'Bottom Width (in)',
                          suffixText: 'in',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _shawlLengthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) {
                          setState(() {});
                          _emitUpdate();
                        },
                        decoration: const InputDecoration(
                          labelText: 'Shawl Length (m)',
                          suffixText: 'm',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _shawlWidthCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => _emitUpdate(),
                        decoration: const InputDecoration(
                          labelText: 'Shawl Width (in)',
                          suffixText: 'in',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Neck, Sleeve, Pant Type, Style & For Tailor Notes (Handwritten Page 1 & 2)
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Neck, Sleeve, Pant Type & Tailor Instructions',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _neckCtrl,
                        onChanged: (_) => _emitUpdate(),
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
                        onChanged: (_) => _emitUpdate(),
                        decoration: const InputDecoration(
                          labelText: 'Sleeve Style',
                          hintText: 'Elbow, 3/4 Puff, Full',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _pantTypeCtrl,
                        onChanged: (_) => _emitUpdate(),
                        decoration: const InputDecoration(
                          labelText: 'Pant Type',
                          hintText: 'Cigarette, Straight, Palazzo',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _styleNoteCtrl,
                        onChanged: (_) => _emitUpdate(),
                        decoration: const InputDecoration(
                          labelText: 'Style Reference',
                          hintText: 'Hard copy style note',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _forTailorCtrl,
                  maxLines: 2,
                  onChanged: (_) => _emitUpdate(),
                  decoration: const InputDecoration(
                    labelText: 'For Tailor (Master Notes)',
                    hintText: 'Special cutting/piping/zari instructions...',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Customer Lining (Top & Pant)
          AtelierCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Customer-Provided Lining (Top & Pant)',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Top Lining Given? (Yes / No)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  value: _liningAvailable,
                  activeTrackColor: AppColors.crimsonRed,
                  onChanged: (v) {
                    setState(() => _liningAvailable = v);
                    _emitUpdate();
                  },
                ),
                if (_liningAvailable) ...[
                  TextFormField(
                    controller: _liningQtyCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _emitUpdate(),
                    decoration: const InputDecoration(
                      labelText: 'Top Lining Quantity (m)',
                      suffixText: 'm',
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Pant Lining Given? (Yes / No)',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  value: _pantLiningAvailable,
                  activeTrackColor: AppColors.crimsonRed,
                  onChanged: (v) {
                    setState(() => _pantLiningAvailable = v);
                    _emitUpdate();
                  },
                ),
                if (_pantLiningAvailable) ...[
                  TextFormField(
                    controller: _pantLiningQtyCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _emitUpdate(),
                    decoration: const InputDecoration(
                      labelText: 'Pant Lining — How Many Meters? (m)',
                      suffixText: 'm',
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 2,
                  onChanged: (_) => _emitUpdate(),
                  decoration: const InputDecoration(
                    labelText: 'Fabric Handling Notes',
                    hintText: 'Pre-wash status, selvedge instructions...',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoUploadTile extends StatelessWidget {
  final String title;
  final String imageKey;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onRemove;

  const _PhotoUploadTile({
    required this.title,
    required this.imageKey,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imageKey.isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.softSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warmGreige),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          if (hasImage)
            Row(
              children: [
                CustomerFabricPhotoVisual(
                  imageKey: imageKey,
                  width: 70,
                  height: 70,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        SampleFabricPhotoPreset.resolve(imageKey).label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          SecondaryButton(
                            label: 'Replace',
                            icon: Icons.photo_library_outlined,
                            height: 36,
                            onPressed: onGallery,
                          ),
                          SecondaryButton(
                            label: 'Remove',
                            icon: Icons.delete_outline_rounded,
                            height: 36,
                            foregroundColor: AppColors.crimsonRed,
                            onPressed: onRemove,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Camera',
                    icon: Icons.camera_alt_outlined,
                    height: 40,
                    expand: true,
                    onPressed: onCamera,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SecondaryButton(
                    label: 'Gallery',
                    icon: Icons.photo_library_outlined,
                    height: 40,
                    expand: true,
                    onPressed: onGallery,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Standalone screen to add or edit a customer-owned fabric directly in Customer Profile Inventory.
class CustomerFabricScreen extends StatefulWidget {
  final CustomerModel customer;
  final CustomerFabricModel? existingFabric;

  const CustomerFabricScreen({
    super.key,
    required this.customer,
    this.existingFabric,
  });

  @override
  State<CustomerFabricScreen> createState() => _CustomerFabricScreenState();
}

class _CustomerFabricScreenState extends State<CustomerFabricScreen> {
  final _formKey = GlobalKey<FormState>();
  late CustomerFabricModel _draft;

  bool get _isEditing => widget.existingFabric != null;

  @override
  void initState() {
    super.initState();
    _draft = widget.existingFabric ??
        CustomerFabricModel(
          id: '',
          customerId: widget.customer.customerId,
          fabricDescription: '',
          topLength: 2.50,
          topWidth: 44,
          bottomLength: 2.00,
          bottomWidth: 44,
        );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final svc = AtelierScope.read(context).measurementService;
    if (_isEditing) {
      svc.updateCustomerFabric(_draft);
    } else {
      svc.addCustomerFabric(_draft);
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Updated fabric details for ${widget.customer.name}.'
              : 'Saved own fabric to ${widget.customer.name}\'s inventory.',
        ),
      ),
    );
    Navigator.of(context).pop(_draft);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: _isEditing ? 'Edit Own Fabric' : 'Own Fabric Intake',
        subtitle: '${widget.customer.customerId} • ${widget.customer.name}',
      ),
      body: ResponsivePageBody(
        maxWidth: 740,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: CustomerFabricPane(
                  customerId: widget.customer.customerId,
                  formKey: _formKey,
                  initialFabric: _draft,
                  onChanged: (cf) => _draft = cf,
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
                  label: _isEditing
                      ? 'Save Fabric Changes'
                      : 'Save to Customer Fabric Inventory',
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
