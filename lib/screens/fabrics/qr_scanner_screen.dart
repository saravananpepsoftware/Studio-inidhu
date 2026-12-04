import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/fabric_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/secondary_button.dart';
import '../../widgets/status_badge.dart';

/// Frontend QR Code scanner simulation screen with animated viewfinder,
/// manual fabric picker, and instant availability/price/width preview.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _beamCtrl;
  final TextEditingController _codeCtrl = TextEditingController();
  FabricModel? _matchedFabric;
  bool _isScanning = false;
  int _simIndex = 0;

  @override
  void initState() {
    super.initState();
    _beamCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _beamCtrl.dispose();
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _simulateScan() async {
    final fabrics = AtelierScope.read(context).fabricService.fabrics;
    if (fabrics.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No fabrics in inventory yet. Add a fabric first.'),
        ),
      );
      return;
    }

    setState(() => _isScanning = true);
    await Future.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;

    final chosen = fabrics[_simIndex % fabrics.length];
    _simIndex++;
    setState(() {
      _isScanning = false;
      _matchedFabric = chosen;
      _codeCtrl.text = chosen.qrCode;
    });
  }

  void _lookupCode(String input) {
    final found = AtelierScope.read(context).fabricService.findByCodeOrQr(input);
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No fabric matched "$input".')),
      );
      return;
    }
    setState(() => _matchedFabric = found);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final fabrics = controller.fabricService.fabrics;
    final currency = controller.billingService.currencySymbol;

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: const CustomAppBar(
        title: 'Scan Fabric QR Code',
        subtitle: 'Simulate QR scan or select a fabric bolt manually',
      ),
      body: ResponsivePageBody(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Simulated Camera Scanner Frame
            AtelierCard(
              backgroundColor: AppColors.charcoalBlack,
              borderColor: AppColors.charcoalBlack,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    height: 190,
                    width: 190,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppColors.warmGreige.withValues(alpha: 0.4),
                              width: 1.5,
                            ),
                            color: Colors.white.withValues(alpha: 0.05),
                          ),
                        ),
                        Icon(
                          Icons.qr_code_2_rounded,
                          size: 110,
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                        AnimatedBuilder(
                          animation: _beamCtrl,
                          builder: (_, _) {
                            return Positioned(
                              top: 16 + (_beamCtrl.value * 150),
                              left: 14,
                              right: 14,
                              child: Container(
                                height: 2.5,
                                decoration: BoxDecoration(
                                  color: AppColors.crimsonRed,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isScanning
                        ? 'Decoding fabric QR label...'
                        : 'Align fabric roll QR tag inside frame',
                    style: const TextStyle(
                      color: AppColors.softIvory,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(
                    label: _isScanning ? 'Scanning...' : 'Scan QR Code',
                    icon: Icons.qr_code_scanner_rounded,
                    isLoading: _isScanning,
                    onPressed: _simulateScan,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Manual Code Lookup
            AtelierCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Enter Code or Select Manually',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _codeCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'e.g. FAB-001 or QR-FAB-001',
                            isDense: true,
                          ),
                          onSubmitted: _lookupCode,
                        ),
                      ),
                      const SizedBox(width: 8),
                      SecondaryButton(
                        label: 'Lookup',
                        height: 46,
                        onPressed: () => _lookupCode(_codeCtrl.text),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<FabricModel>(
                    initialValue: _matchedFabric,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Manual Fabric Selector',
                      isDense: true,
                    ),
                    items: [
                      for (final f in fabrics)
                        DropdownMenuItem(
                          value: f,
                          child: Text(
                            '${f.fabricCode} — ${f.fabricName}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13.5),
                          ),
                        ),
                    ],
                    onChanged: (f) {
                      if (f != null) {
                        setState(() {
                          _matchedFabric = f;
                          _codeCtrl.text = f.qrCode;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),

            if (_matchedFabric != null) ...[
              const SizedBox(height: 14),
              AtelierCard(
                borderColor: AppColors.crimsonRed,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        FabricSwatchVisual.fromFabric(
                          _matchedFabric!,
                          width: 72,
                          height: 72,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StatusBadge.highlight(_matchedFabric!.qrCode),
                              const SizedBox(height: 6),
                              Text(
                                _matchedFabric!.fabricName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                _matchedFabric!.category,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.subtleText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        _MiniMetric(
                          label: 'Price / m',
                          value: AppFormatters.currency(
                            _matchedFabric!.pricePerMeter,
                            symbol: currency,
                          ),
                        ),
                        _MiniMetric(
                          label: 'Length',
                          value: AppFormatters.meters(_matchedFabric!.length),
                        ),
                        _MiniMetric(
                          label: 'Width',
                          value:
                              '${AppFormatters.cleanNumber(_matchedFabric!.width)}"',
                        ),
                        _MiniMetric(
                          label: 'Stock',
                          value: AppFormatters.meters(
                            _matchedFabric!.stockQuantity,
                          ),
                        ),
                        _MiniMetric(
                          label: 'Status',
                          value: _matchedFabric!.stockQuantity > 0
                              ? 'Available'
                              : 'Out of Stock',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Select This Fabric',
                      icon: Icons.check_rounded,
                      onPressed: () =>
                          Navigator.of(context).pop(_matchedFabric),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;

  const _MiniMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11.5, color: AppColors.subtleText),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.charcoalBlack,
          ),
        ),
      ],
    );
  }
}
