import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/measurement_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_badge.dart';
import 'top_measurements_screen.dart';

/// Select Top and Bottom trial sample sizes (XS..4XL or Custom),
/// automatically loading predefined size measurements into the measurement entry screen.
class TrialSizeSelectionScreen extends StatefulWidget {
  final CustomerModel customer;
  final bool isPostRegistrationFlow;

  const TrialSizeSelectionScreen({
    super.key,
    required this.customer,
    this.isPostRegistrationFlow = false,
  });

  @override
  State<TrialSizeSelectionScreen> createState() =>
      _TrialSizeSelectionScreenState();
}

class _TrialSizeSelectionScreenState extends State<TrialSizeSelectionScreen> {
  String _topSize = 'M';
  String _bottomSize = 'M';
  final _customSizeNoteCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final latest = AtelierScope.read(context)
          .measurementService
          .latestForCustomer(widget.customer.customerId);
      if (latest != null) {
        _topSize = AppConstants.trialSizes.contains(latest.trialTopSize)
            ? latest.trialTopSize
            : 'Custom';
        _bottomSize = AppConstants.trialSizes.contains(latest.trialBottomSize)
            ? latest.trialBottomSize
            : 'Custom';
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _customSizeNoteCtrl.dispose();
    super.dispose();
  }

  Future<void> _proceedToMeasurements() async {
    final measurementSvc = AtelierScope.read(context).measurementService;
    final topTemplate = measurementSvc.topTemplateForSize(_topSize);
    final bottomTemplate = measurementSvc.bottomTemplateForSize(_bottomSize);

    final topLabel = _topSize == 'Custom' && _customSizeNoteCtrl.text.trim().isNotEmpty
        ? 'Custom (${_customSizeNoteCtrl.text.trim()})'
        : _topSize;

    final savedRecord = await Navigator.of(context).push<MeasurementModel>(
      MaterialPageRoute(
        builder: (_) => TopMeasurementsScreen(
          customer: widget.customer,
          trialTopSize: topLabel,
          trialBottomSize: _bottomSize,
          initialTop: topTemplate,
          initialBottom: bottomTemplate,
        ),
      ),
    );

    if (savedRecord != null && mounted) {
      Navigator.of(context).pop(savedRecord);
    }
  }

  @override
  Widget build(BuildContext context) {
    final measurementSvc = AtelierScope.of(context).measurementService;
    final topPreview = measurementSvc.topTemplateForSize(_topSize);
    final bottomPreview = measurementSvc.bottomTemplateForSize(_bottomSize);

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Trial Sample Size',
        subtitle: '${widget.customer.customerId} • ${widget.customer.name}',
      ),
      body: ResponsivePageBody(
        maxWidth: 740,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.isPostRegistrationFlow)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: AtelierCard(
                          backgroundColor: AppColors.statusConfirmedBg,
                          borderColor: AppColors.statusConfirmed
                              .withValues(alpha: 0.3),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle_outline_rounded,
                                color: AppColors.statusConfirmed,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Customer ${widget.customer.customerId} registered. Select Top & Bottom trial samples to prefill measurements.',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.charcoalBlack,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    AtelierCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  '1. Top Trial Sample Size',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusBadge.highlight('Size $_topSize'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _SizeGrid(
                            selectedSize: _topSize,
                            onSelected: (s) => setState(() => _topSize = s),
                          ),
                          if (_topSize == 'Custom') ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _customSizeNoteCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Custom Trial Size Label / Note',
                                hintText: 'e.g. Petite Custom L-Upper',
                              ),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.softIvory,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.warmGreige),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _PreviewMetric(
                                  label: 'Chest',
                                  value: AppFormatters.inches(topPreview.chest),
                                ),
                                _PreviewMetric(
                                  label: 'Waist',
                                  value: AppFormatters.inches(topPreview.waist),
                                ),
                                _PreviewMetric(
                                  label: 'Seat',
                                  value: AppFormatters.inches(topPreview.seat),
                                ),
                                _PreviewMetric(
                                  label: 'Kurti',
                                  value: AppFormatters.inches(
                                    topPreview.garmentLengthKurti,
                                  ),
                                ),
                              ],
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
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  '2. Bottom Trial Sample Size',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              StatusBadge.highlight('Size $_bottomSize'),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _SizeGrid(
                            selectedSize: _bottomSize,
                            onSelected: (s) => setState(() => _bottomSize = s),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.softIvory,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.warmGreige),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _PreviewMetric(
                                  label: 'Pant Length',
                                  value: AppFormatters.inches(
                                    bottomPreview.pantLength,
                                  ),
                                ),
                                _PreviewMetric(
                                  label: 'Elastic',
                                  value: AppFormatters.inches(
                                    bottomPreview.elasticMeasurement,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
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
                  label: 'Save Trial Size & Enter Measurements',
                  icon: Icons.straighten_rounded,
                  onPressed: _proceedToMeasurements,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SizeGrid extends StatelessWidget {
  final String selectedSize;
  final ValueChanged<String> onSelected;

  const _SizeGrid({required this.selectedSize, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final size in AppConstants.trialSizes)
          InkWell(
            onTap: () => onSelected(size),
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: selectedSize == size
                    ? AppColors.crimsonRed
                    : AppColors.cardWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selectedSize == size
                      ? AppColors.crimsonRed
                      : AppColors.warmGreige,
                ),
              ),
              child: Text(
                size,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selectedSize == size
                      ? Colors.white
                      : AppColors.charcoalBlack,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PreviewMetric extends StatelessWidget {
  final String label;
  final String value;

  const _PreviewMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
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

