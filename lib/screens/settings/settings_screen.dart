import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';

/// Atelier Settings screen for business metadata, billing defaults, currency, and alert toggles.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _ownerCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _addressCtrl;
  late TextEditingController _liningRateCtrl;
  late TextEditingController _contrastRateCtrl;
  late TextEditingController _swatchMetersCtrl;
  late String _currency;
  late bool _lowStockAlerts;
  late bool _readyReminders;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final b = AtelierScope.read(context).billingService;
      _nameCtrl = TextEditingController(text: b.atelierName);
      _ownerCtrl = TextEditingController(text: b.ownerName);
      _phoneCtrl = TextEditingController(text: b.atelierPhone);
      _addressCtrl = TextEditingController(text: b.atelierAddress);
      _liningRateCtrl = TextEditingController(
        text: AppFormatters.cleanNumber(b.defaultLiningPricePerMeter),
      );
      _contrastRateCtrl = TextEditingController(
        text: AppFormatters.cleanNumber(b.defaultContrastPricePerMeter),
      );
      _swatchMetersCtrl = TextEditingController(
        text: AppFormatters.cleanNumber(b.defaultTrialSwatchMeters),
      );
      _currency = b.currencySymbol;
      _lowStockAlerts = b.lowStockAlertsEnabled;
      _readyReminders = b.readyOrderRemindersEnabled;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ownerCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _liningRateCtrl.dispose();
    _contrastRateCtrl.dispose();
    _swatchMetersCtrl.dispose();
    super.dispose();
  }

  void _save() {
    AtelierScope.read(context).billingService.updateSettings(
          atelierName: _nameCtrl.text.trim(),
          ownerName: _ownerCtrl.text.trim(),
          atelierPhone: _phoneCtrl.text.trim(),
          atelierAddress: _addressCtrl.text.trim(),
          currencySymbol: _currency,
          defaultLiningPricePerMeter:
              double.tryParse(_liningRateCtrl.text.trim()),
          defaultContrastPricePerMeter:
              double.tryParse(_contrastRateCtrl.text.trim()),
          defaultTrialSwatchMeters:
              double.tryParse(_swatchMetersCtrl.text.trim()),
          lowStockAlertsEnabled: _lowStockAlerts,
          readyOrderRemindersEnabled: _readyReminders,
        );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Atelier settings saved.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(
        title: 'Settings',
        subtitle: 'Atelier configuration & tailoring defaults',
      ),
      body: ResponsivePageBody(
        maxWidth: 720,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                children: [
                  AtelierCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Atelier Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Atelier Business Name',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _ownerCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Owner / Head Stylist Name',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Studio Contact Number',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _addressCtrl,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Atelier Address',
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
                          'Billing & Measurement Defaults',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _currency,
                          decoration: const InputDecoration(
                            labelText: 'Currency Symbol',
                          ),
                          items: const [
                            DropdownMenuItem(value: '₹', child: Text('₹ (INR)')),
                            DropdownMenuItem(value: '\$', child: Text('\$ (USD)')),
                            DropdownMenuItem(value: '£', child: Text('£ (GBP)')),
                            DropdownMenuItem(value: '€', child: Text('€ (EUR)')),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _currency = v);
                          },
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _liningRateCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Default Lining / m',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextFormField(
                                controller: _contrastRateCtrl,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Contrast Lining / m',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _swatchMetersCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Default Trial Swatch Length (m)',
                            suffixText: 'm',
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
                          'Notifications & Theme',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Low Fabric Stock Alerts'),
                          value: _lowStockAlerts,
                          activeTrackColor: AppColors.crimsonRed,
                          onChanged: (v) =>
                              setState(() => _lowStockAlerts = v),
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Ready Order Fitting Reminders'),
                          value: _readyReminders,
                          activeTrackColor: AppColors.crimsonRed,
                          onChanged: (v) =>
                              setState(() => _readyReminders = v),
                        ),
                        const Divider(height: 12),
                        const ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Measurement Unit'),
                          subtitle: Text('Inches (in) — Atelier Standard'),
                          trailing: Text(
                            'in',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Appearance'),
                          subtitle: Text('Soft Ivory Light Atelier Theme'),
                          trailing: Text(
                            'Light Only',
                            style: TextStyle(fontWeight: FontWeight.w700),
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
                  label: 'Save Settings',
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

