import 'package:flutter/material.dart';
import '../../app/app_state.dart';
import '../../models/customer_model.dart';
import '../../models/fabric_model.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/atelier_visuals.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_badge.dart';
import 'qr_scanner_screen.dart';

/// Trial Fabric Swatch Experience (~1m trial swatches issued to customers).
class FabricSwatchScreen extends StatefulWidget {
  final FabricModel? initialFabric;

  const FabricSwatchScreen({super.key, this.initialFabric});

  @override
  State<FabricSwatchScreen> createState() => _FabricSwatchScreenState();
}

class _FabricSwatchScreenState extends State<FabricSwatchScreen> {
  SwatchStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    if (widget.initialFabric != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showIssueSwatchSheet(context, widget.initialFabric);
      });
    }
  }

  Future<void> _showIssueSwatchSheet(
    BuildContext context, [
    FabricModel? preselectedFabric,
  ]) async {
    final controller = AtelierScope.read(context);
    if (controller.fabricService.fabrics.isEmpty ||
        controller.customerService.customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Add at least one customer and one fabric before issuing a swatch.',
          ),
        ),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _IssueSwatchSheet(preselectedFabric: preselectedFabric),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final swatches = controller.fabricService.swatches
        .where((s) => _filterStatus == null || s.status == _filterStatus)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.softIvory,
      appBar: CustomAppBar(
        title: 'Fabric Swatch Experience',
        subtitle: 'Track ~1m trial swatches given, returned, and selected',
        actions: [
          IconButton(
            tooltip: 'Scan QR in Swatches',
            onPressed: () async {
              final scanned = await Navigator.of(context).push<FabricModel>(
                MaterialPageRoute(builder: (_) => const QrScannerScreen()),
              );
              if (scanned != null && context.mounted) {
                _showIssueSwatchSheet(context, scanned);
              }
            },
            icon: const Icon(Icons.qr_code_scanner_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: () => _showIssueSwatchSheet(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Issue'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.crimsonRed,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 38),
              ),
            ),
          ),
        ],
      ),
      body: ResponsivePageBody(
        maxWidth: 820,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('All Swatches'),
                      selected: _filterStatus == null,
                      onSelected: (_) => setState(() => _filterStatus = null),
                      selectedColor: AppColors.crimsonRed,
                      labelStyle: TextStyle(
                        color: _filterStatus == null
                            ? Colors.white
                            : AppColors.charcoalBlack,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    for (final st in SwatchStatus.values) ...[
                      ChoiceChip(
                        label: Text(st.label),
                        selected: _filterStatus == st,
                        onSelected: (_) => setState(() => _filterStatus = st),
                        selectedColor: AppColors.crimsonRed,
                        labelStyle: TextStyle(
                          color: _filterStatus == st
                              ? Colors.white
                              : AppColors.charcoalBlack,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            ),
            Expanded(
              child: swatches.isEmpty
                  ? EmptyState(
                      icon: Icons.style_outlined,
                      title: 'No swatches tracked',
                      message:
                          'Issue a ~1 meter trial fabric swatch for a customer to evaluate drape and color.',
                      actionLabel: 'Issue Trial Swatch',
                      onAction: () => _showIssueSwatchSheet(context),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                      itemCount: swatches.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (_, idx) {
                        final sw = swatches[idx];
                        final fabric = controller.fabricService
                            .findByCodeOrQr(sw.fabricCode);

                        return AtelierCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (fabric != null) ...[
                                    FabricSwatchVisual.fromFabric(
                                      fabric,
                                      width: 60,
                                      height: 60,
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            StatusBadge.neutral(sw.fabricCode),
                                            const SizedBox(width: 6),
                                            StatusBadge.swatchStatus(sw.status),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          sw.fabricName,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${sw.customerName} (${sw.customerId}) • ${AppFormatters.meters(sw.trialLengthMeters)} trial • ${AppFormatters.date(sw.issuedDate)}',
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
                              if (sw.notes.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  sw.notes,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.subtleText,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final st in SwatchStatus.values)
                                    ChoiceChip(
                                      label: Text(
                                        st.label,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: sw.status == st
                                              ? Colors.white
                                              : AppColors.charcoalBlack,
                                        ),
                                      ),
                                      selected: sw.status == st,
                                      selectedColor: AppColors.charcoalBlack,
                                      onSelected: (_) => controller
                                          .fabricService
                                          .updateSwatchStatus(sw.id, st),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueSwatchSheet extends StatefulWidget {
  final FabricModel? preselectedFabric;

  const _IssueSwatchSheet({this.preselectedFabric});

  @override
  State<_IssueSwatchSheet> createState() => _IssueSwatchSheetState();
}

class _IssueSwatchSheetState extends State<_IssueSwatchSheet> {
  late FabricModel _selectedFabric;
  late CustomerModel _selectedCustomer;
  late final TextEditingController _lengthCtrl;
  final _notesCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final controller = AtelierScope.read(context);
      _selectedFabric =
          widget.preselectedFabric ?? controller.fabricService.fabrics.first;
      _selectedCustomer = controller.customerService.customers.first;
      _lengthCtrl = TextEditingController(
        text: controller.billingService.defaultTrialSwatchMeters
            .toStringAsFixed(2),
      );
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _lengthCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AtelierScope.of(context);
    final fabrics = controller.fabricService.fabrics;
    final customers = controller.customerService.customers;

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
            'Issue ~1m Trial Fabric Swatch',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<FabricModel>(
            initialValue: _selectedFabric,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Fabric'),
            items: [
              for (final f in fabrics)
                DropdownMenuItem(
                  value: f,
                  child: Text(
                    '${f.fabricCode} — ${f.fabricName}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (f) {
              if (f != null) setState(() => _selectedFabric = f);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<CustomerModel>(
            initialValue: _selectedCustomer,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Customer'),
            items: [
              for (final c in customers)
                DropdownMenuItem(
                  value: c,
                  child: Text(
                    '${c.customerId} — ${c.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (c) {
              if (c != null) setState(() => _selectedCustomer = c);
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _lengthCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Trial Swatch Length (m)',
              suffixText: 'm',
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesCtrl,
            decoration: const InputDecoration(
              labelText: 'Notes',
              hintText: 'Drape check, daylight comparison...',
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Mark Swatch Given to Customer',
            icon: Icons.style_outlined,
            onPressed: () {
              final meters = double.tryParse(_lengthCtrl.text.trim()) ?? 1.0;
              controller.fabricService.issueSwatch(
                fabric: _selectedFabric,
                customerId: _selectedCustomer.customerId,
                customerName: _selectedCustomer.name,
                trialLengthMeters: meters,
                notes: _notesCtrl.text,
              );
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Issued ${AppFormatters.meters(meters)} swatch of ${_selectedFabric.fabricCode} to ${_selectedCustomer.name}.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
