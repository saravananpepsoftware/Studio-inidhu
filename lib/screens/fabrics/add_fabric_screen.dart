import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
import '../../utils/constants.dart';
import '../../utils/validators.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';

/// Form to add a new fabric bolt or unstitched salwar material to atelier inventory.
class AddFabricScreen extends StatefulWidget {
  const AddFabricScreen({super.key});

  @override
  State<AddFabricScreen> createState() => _AddFabricScreenState();
}

class _AddFabricScreenState extends State<AddFabricScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _codeCtrl;
  final _nameCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController(text: '20.0');
  final _widthCtrl = TextEditingController(text: '44');
  final _priceCtrl = TextEditingController(text: '950');
  final _stockCtrl = TextEditingController(text: '20.0');
  final _descCtrl = TextEditingController();

  String _category = AppConstants.fabricCategories.first;
  bool _liningAvailable = true;
  FabricPatternType _pattern = FabricPatternType.linenWeave;
  int _colorIndex = 0;
  bool _initialized = false;

  static const List<(String, Color, Color)> _colorOptions = [
    ('Soft Ivory', Color(0xFFF3ECE0), Color(0xFFC5BCA9)),
    ('Crimson Silk', Color(0xFFB52B24), Color(0xFFE0B46B)),
    ('Warm Greige', Color(0xFFD6D0C4), Color(0xFF8F877B)),
    ('Charcoal', Color(0xFF2B2A29), Color(0xFF5D5953)),
    ('Emerald', Color(0xFF28594B), Color(0xFF84AE9F)),
    ('Midnight Navy', Color(0xFF222A3A), Color(0xFF586B92)),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final code = AtelierScope.read(context)
          .fabricService
          .generateNextFabricCode();
      _codeCtrl = TextEditingController(text: code);
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _nameCtrl.dispose();
    _lengthCtrl.dispose();
    _widthCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final palette = _colorOptions[_colorIndex];
    final created = AtelierScope.read(context).fabricService.addFabric(
          fabricName: _nameCtrl.text,
          fabricCode: _codeCtrl.text,
          category: _category,
          length: double.parse(_lengthCtrl.text.trim()),
          width: double.parse(_widthCtrl.text.trim()),
          pricePerMeter: double.parse(_priceCtrl.text.trim()),
          stockQuantity: double.parse(_stockCtrl.text.trim()),
          liningAvailable: _liningAvailable,
          description: _descCtrl.text.trim().isEmpty
              ? 'Bespoke ${palette.$1} fabric added to atelier stock.'
              : _descCtrl.text,
          primaryColor: palette.$2,
          accentColor: palette.$3,
          patternType: _pattern,
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${created.fabricName} (${created.fabricCode}).'),
      ),
    );
    Navigator.of(context).pop(created);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _colorOptions[_colorIndex];

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(
        title: 'Add In-House Fabric',
        subtitle: 'Auto-generates QR code tag & inventory entry',
      ),
      body: ResponsivePageBody(
        maxWidth: 720,
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    AtelierCard(
                      child: Row(
                        children: [
                          FabricSwatchVisual(
                            primaryColor: palette.$2,
                            accentColor: palette.$3,
                            patternType: _pattern,
                            width: 84,
                            height: 84,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _nameCtrl.text.trim().isEmpty
                                      ? 'Fabric Swatch Preview'
                                      : _nameCtrl.text.trim(),
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'QR Tag: QR-${_codeCtrl.text.trim().toUpperCase()}',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.crimsonRed,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    for (var i = 0; i < _colorOptions.length; i++)
                                      GestureDetector(
                                        onTap: () =>
                                            setState(() => _colorIndex = i),
                                        child: Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            color: _colorOptions[i].$2,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: _colorIndex == i
                                                  ? AppColors.crimsonRed
                                                  : AppColors.warmGreige,
                                              width: _colorIndex == i ? 2.5 : 1,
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
                      ),
                    ),
                    const SizedBox(height: 14),
                    AtelierCard(
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _codeCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Fabric Code *'),
                            validator: (v) => AppValidators.requiredText(
                              v,
                              fieldName: 'Fabric code',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _nameCtrl,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(
                              labelText: 'Fabric Name *',
                              hintText: 'e.g. Kanchipuram Tissue Organza',
                            ),
                            validator: (v) => AppValidators.requiredText(
                              v,
                              fieldName: 'Fabric name',
                            ),
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration:
                                const InputDecoration(labelText: 'Category'),
                            items: [
                              for (final cat in AppConstants.fabricCategories)
                                DropdownMenuItem(value: cat, child: Text(cat)),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _category = v);
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<FabricPatternType>(
                            initialValue: _pattern,
                            decoration: const InputDecoration(
                              labelText: 'Weave / Print Texture',
                            ),
                            items: [
                              for (final p in FabricPatternType.values)
                                DropdownMenuItem(
                                  value: p,
                                  child: Text(p.name),
                                ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _pattern = v);
                            },
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _priceCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Price / Meter *',
                                  ),
                                  validator: (v) =>
                                      AppValidators.positiveNumber(
                                    v,
                                    label: 'Price',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _stockCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Stock (m) *',
                                    suffixText: 'm',
                                  ),
                                  validator: (v) =>
                                      AppValidators.positiveNumber(
                                    v,
                                    label: 'Stock',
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
                                  controller: _lengthCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Bolt Length (m) *',
                                    suffixText: 'm',
                                  ),
                                  validator: (v) =>
                                      AppValidators.positiveNumber(
                                    v,
                                    label: 'Length',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextFormField(
                                  controller: _widthCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Width (in) *',
                                    suffixText: 'in',
                                  ),
                                  validator: (v) =>
                                      AppValidators.positiveNumber(
                                    v,
                                    label: 'Width',
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SwitchListTile.adaptive(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Lining Recommended / Available'),
                            value: _liningAvailable,
                            activeTrackColor: AppColors.crimsonRed,
                            onChanged: (v) =>
                                setState(() => _liningAvailable = v),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Fabric Description',
                              hintText: 'Drape, weave origin, care instructions...',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                    label: 'Save Fabric to Inventory',
                    icon: Icons.check_rounded,
                    onPressed: _save,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

