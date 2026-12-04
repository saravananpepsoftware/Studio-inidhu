import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../data/size_templates.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/status_badge.dart';
import '../fabrics/fabric_swatch_screen.dart';
import '../settings/settings_screen.dart';

/// Atelier Profile tab providing staff overview, size chart inspector, swatch hub, and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final billingSvc = controller.billingService;

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: AppBar(
        title: const Text('Atelier Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ResponsivePageBody(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 108),
          children: [
            AtelierCard(
              child: Row(
                children: [
                  const AtelierLogoMark(size: 56),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          billingSvc.atelierName,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          AppConstants.brandTagline,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.subtleText,
                          ),
                        ),
                        const SizedBox(height: 6),
                        StatusBadge.neutral(billingSvc.atelierPhone),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            AtelierCard(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  _ProfileTile(
                    icon: Icons.straighten_rounded,
                    title: 'Trial Sample Size Templates (XS–4XL)',
                    subtitle:
                        'Inspect predefined top & bottom measurement charts',
                    onTap: () => _showSizeChartSheet(context),
                  ),
                  const Divider(height: 1),
                  _ProfileTile(
                    icon: Icons.style_outlined,
                    title: 'Fabric Swatch Experience',
                    subtitle:
                        '${controller.fabricService.swatches.length} active ~1m trial swatches tracked',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const FabricSwatchScreen(),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                  _ProfileTile(
                    icon: Icons.engineering_outlined,
                    title: 'Masters (Tailoring Team)',
                    subtitle:
                        '${controller.masters.length} master tailor(s) configured',
                    onTap: () => _showMastersSheet(context),
                  ),
                  const Divider(height: 1),
                  _ProfileTile(
                    icon: Icons.settings_outlined,
                    title: 'Atelier Settings & Defaults',
                    subtitle:
                        'Lining rates, trial swatch length, currency & alerts',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Local Storage',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'All customer profiles, measurements, fabric inventory, and orders are saved automatically in local storage and stay available across page refreshes.',
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: AppColors.mutedCharcoal,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await ConfirmationDialog.show(
                        context,
                        title: 'Clear All Local Data?',
                        message:
                            'Remove all customers, measurements, fabrics, and orders from local state?',
                        confirmLabel: 'Clear Data',
                        isDestructive: true,
                      );
                      if (ok && context.mounted) {
                        controller.clearAllData();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All local records cleared.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(
                      Icons.delete_sweep_outlined,
                      color: AppColors.crimsonRed,
                    ),
                    label: const Text(
                      'Clear All Data',
                      style: TextStyle(color: AppColors.crimsonRed),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showMastersSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => const _MastersSheet(),
    );
  }

  void _showSizeChartSheet(BuildContext context) {
    var selectedSize = 'M';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final top = SizeTemplates.topForSize(selectedSize);
            final bottom = SizeTemplates.bottomForSize(selectedSize);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Trial Sample Size Chart (Inches)',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final s in AppConstants.trialSizes) ...[
                            ChoiceChip(
                              label: Text(s),
                              selected: selectedSize == s,
                              selectedColor: AppColors.crimsonRed,
                              labelStyle: TextStyle(
                                color: selectedSize == s
                                    ? Colors.white
                                    : AppColors.charcoalBlack,
                                fontWeight: FontWeight.w700,
                              ),
                              onSelected: (_) =>
                                  setModalState(() => selectedSize = s),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        _ChartStat('Chest', top.chest),
                        _ChartStat('Waist', top.waist),
                        _ChartStat('Seat', top.seat),
                        _ChartStat('Shoulder', top.shoulder),
                        _ChartStat('Armhole', top.armholeDepth),
                        _ChartStat('Kurti Len', top.garmentLengthKurti),
                        _ChartStat('Gown Len', top.garmentLengthGown),
                        _ChartStat('Pant Len', bottom.pantLength),
                        _ChartStat('Elastic', bottom.elasticMeasurement),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _ChartStat extends StatelessWidget {
  final String label;
  final double val;

  const _ChartStat(this.label, this.val);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.softIvory,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warmGreige),
      ),
      child: Text(
        '$label: ${AppFormatters.inches(val)}',
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ProfileTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.softIvory,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: AppColors.charcoalBlack, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12.5, color: AppColors.subtleText),
      ),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _MastersSheet extends StatefulWidget {
  const _MastersSheet();

  @override
  State<_MastersSheet> createState() => _MastersSheetState();
}

class _MastersSheetState extends State<_MastersSheet> {
  final _nameCtrl = TextEditingController();
  final _specialtyCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _specialtyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final masters = controller.masters;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        16,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Masters (Tailoring Team)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Master Name',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _specialtyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Specialty',
                    hintText: 'Gowns, Kurtis, Pants',
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                if (_nameCtrl.text.trim().isEmpty) return;
                controller.addMaster(
                  name: _nameCtrl.text,
                  specialty: _specialtyCtrl.text.trim().isEmpty
                      ? 'All Custom Tailoring'
                      : _specialtyCtrl.text,
                );
                _nameCtrl.clear();
                _specialtyCtrl.clear();
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Master Tailor'),
            ),
          ),
          const SizedBox(height: 14),
          if (masters.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No masters added yet.',
                style: TextStyle(color: AppColors.mutedCharcoal),
              ),
            )
          else
            for (final m in masters)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  m.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(m.specialty),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppColors.crimsonRed,
                  ),
                  onPressed: () => controller.removeMaster(m.id),
                ),
              ),
        ],
      ),
    );
  }
}

