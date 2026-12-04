import 'package:flutter/material.dart';
import '../models/customer_fabric_model.dart';
import '../models/customer_model.dart';
import '../models/measurement_model.dart';
import '../models/shawl_model.dart';
import '../utils/constants.dart';
import '../utils/formatters.dart';
import 'atelier_visuals.dart';
import 'status_badge.dart';

/// Official printable-style Client ID Card issued for each registered customer.
class CustomerIdCardVisual extends StatelessWidget {
  final CustomerModel customer;

  const CustomerIdCardVisual({super.key, required this.customer});

  @override
  Widget build(BuildContext context) {
    return AtelierCard(
      padding: EdgeInsets.zero,
      borderColor: AppColors.charcoalBlack,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.charcoalBlack,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppConstants.cardRadius - 1),
              ),
            ),
            child: Row(
              children: [
                const AtelierLogoMark(size: 32),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'INDHU CUSTOMISATION UNIT',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.7,
                        ),
                      ),
                      Text(
                        'CLIENT ID CARD',
                        style: TextStyle(
                          color: AppColors.warmGreige,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.crimsonRed,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    customer.customerId,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _IdLine('Primary', customer.primaryContact),
                      if (customer.secondaryContact.isNotEmpty)
                        _IdLine('Secondary', customer.secondaryContact),
                      _IdLine(
                        'Address',
                        customer.address.isEmpty
                            ? 'Not provided'
                            : customer.address,
                      ),
                      const SizedBox(height: 6),
                      StatusBadge(
                        label: customer.whatsappVerified
                            ? 'WhatsApp Accessible'
                            : customer.whatsappStatus,
                        foregroundColor: customer.whatsappVerified
                            ? AppColors.statusConfirmed
                            : AppColors.mutedCharcoal,
                        backgroundColor: customer.whatsappVerified
                            ? AppColors.statusConfirmedBg
                            : AppColors.statusNeutralBg,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                QrMatrixGraphic(data: customer.customerId, size: 78),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IdLine extends StatelessWidget {
  final String label;
  final String value;

  const _IdLine(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(
        '$label: $value',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 12.5,
          color: AppColors.mutedCharcoal,
        ),
      ),
    );
  }
}

/// Punched Measurement Image Spec Sheet stored in customer inventory ("final pic"),
/// displaying First Created Date, Updated Date, and `(edited)` annotations on changed values & note.
class PunchedMeasurementCard extends StatelessWidget {
  final CustomerModel customer;
  final MeasurementModel record;

  const PunchedMeasurementCard({
    super.key,
    required this.customer,
    required this.record,
  });

  @override
  Widget build(BuildContext context) {
    final topMap = record.topMeasurements.toMap();

    return AtelierCard(
      borderColor: AppColors.charcoalBlack,
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.softSurface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppConstants.cardRadius - 1),
              ),
              border: Border(bottom: BorderSide(color: AppColors.warmGreige)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Icon(
                      Icons.photo_filter_outlined,
                      size: 18,
                      color: AppColors.charcoalBlack,
                    ),
                    const Text(
                      'PUNCHED MEASUREMENT SPEC',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    StatusBadge.neutral(record.recordId),
                    if (record.isEdited) StatusBadge.highlight('(edited)'),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${customer.customerId} • ${customer.name}  |  Top ${record.trialTopSize} • Bottom ${record.trialBottomSize}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'First Created: ${AppFormatters.date(record.firstCreatedDate)}'
                  '${record.isEdited ? '  •  Updated: ${AppFormatters.date(record.measurementDate)}' : ''}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.subtleText,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final section in TopMeasurements.sections) ...[
                  Text(
                    section.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                      color: AppColors.royalPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PunchedSectionGrid(
                    items: [
                      for (final spec in TopMeasurements.specs
                          .where((s) => s.section == section))
                        (
                          label: spec.label,
                          value: AppFormatters.inches(topMap[spec.key] ?? 0),
                          edited: record.editedFields.contains(spec.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                const Text(
                  'BOTTOM MEASUREMENTS',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: AppColors.royalPurple,
                  ),
                ),
                const SizedBox(height: 8),
                _PunchedSectionGrid(
                  items: [
                    (
                      label: 'Pant Length',
                      value: AppFormatters.inches(
                        record.bottomMeasurements.pantLength,
                      ),
                      edited: record.editedFields.contains('pantLength'),
                    ),
                    (
                      label: 'Elastic Measurement',
                      value: AppFormatters.inches(
                        record.bottomMeasurements.elasticMeasurement,
                      ),
                      edited:
                          record.editedFields.contains('elasticMeasurement'),
                    ),
                    for (final custom in record.bottomMeasurements.customFields)
                      (
                        label: custom.label,
                        value: AppFormatters.inches(custom.value),
                        edited: false,
                      ),
                  ],
                ),
                if (record.displayNote.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: record.isEdited
                          ? AppColors.crimsonSoft
                          : AppColors.softIvory,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: record.isEdited
                            ? AppColors.crimsonRed.withValues(alpha: 0.4)
                            : AppColors.warmGreige,
                      ),
                    ),
                    child: Text(
                      'Note: ${record.displayNote}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: record.isEdited
                            ? AppColors.crimsonRed
                            : AppColors.charcoalBlack,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PunchedSectionGrid extends StatelessWidget {
  final List<({String label, String value, bool edited})> items;

  const _PunchedSectionGrid({required this.items});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 520 ? 3 : 2;
        const spacing = 8.0;
        final tileWidth =
            (constraints.maxWidth - (spacing * (cols - 1))) / cols;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              _PunchedFieldTile(
                width: tileWidth,
                label: item.label,
                value: item.value,
                edited: item.edited,
              ),
          ],
        );
      },
    );
  }
}

class _PunchedFieldTile extends StatelessWidget {
  final double width;
  final String label;
  final String value;
  final bool edited;

  const _PunchedFieldTile({
    required this.width,
    required this.label,
    required this.value,
    required this.edited,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: edited ? AppColors.crimsonSoft : AppColors.softIvory,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: edited ? AppColors.crimsonRed : AppColors.warmGreige,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            edited ? '$label (edited)' : label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              height: 1.2,
              fontWeight: FontWeight.w600,
              color: edited ? AppColors.crimsonRed : AppColors.subtleText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: edited ? AppColors.crimsonRed : AppColors.obsidianDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Separate Top, Bottom, and Shawl fabric photos punched together on final order summary.
class PunchedFabricPhotosCard extends StatelessWidget {
  final CustomerFabricModel? customerFabric;
  final ShawlModel? shawl;

  const PunchedFabricPhotosCard({
    super.key,
    this.customerFabric,
    this.shawl,
  });

  @override
  Widget build(BuildContext context) {
    final topImg = customerFabric?.topFabricImage ?? '';
    final bottomImg = customerFabric?.bottomFabricImage ?? '';
    final shawlImg = (shawl?.shawlPhoto.isNotEmpty ?? false)
        ? shawl!.shawlPhoto
        : (customerFabric?.shawlFabricImage ?? '');

    if (topImg.isEmpty && bottomImg.isEmpty && shawlImg.isEmpty) {
      return const SizedBox.shrink();
    }

    return AtelierCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.collections_outlined, size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Punched Fabric Photos (Top • Bottom • Shawl)',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              if (topImg.isNotEmpty)
                _PhotoSlotPreview(title: 'Top Fabric', imageKey: topImg),
              if (bottomImg.isNotEmpty)
                _PhotoSlotPreview(title: 'Bottom Fabric', imageKey: bottomImg),
              if (shawlImg.isNotEmpty)
                _PhotoSlotPreview(title: 'Shawl Fabric', imageKey: shawlImg),
            ],
          ),
        ],
      ),
    );
  }
}

class _PhotoSlotPreview extends StatelessWidget {
  final String title;
  final String imageKey;

  const _PhotoSlotPreview({required this.title, required this.imageKey});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomerFabricPhotoVisual(imageKey: imageKey, width: 82, height: 82),
        const SizedBox(height: 4),
        Text(
          title,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
        ),
        Text(
          SampleFabricPhotoPreset.resolve(imageKey).label,
          style: const TextStyle(fontSize: 10.5, color: AppColors.subtleText),
        ),
      ],
    );
  }
}

