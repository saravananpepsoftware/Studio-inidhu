import 'dart:convert';
import 'dart:typed_data';

import '../models/customer_fabric_model.dart';
import '../models/customer_model.dart';
import '../models/fabric_model.dart';
import '../models/garment_model.dart';
import '../models/lining_model.dart';
import '../models/measurement_model.dart';
import '../models/order_model.dart';
import '../models/shawl_model.dart';
import '../widgets/atelier_visuals.dart';
import 'formatters.dart';

/// Pure-Dart PDF 1.4 generator producing clean printable Overall Order Details
/// and Itemized Bill Invoice PDF documents without external dependencies.
class AtelierPdfGenerator {
  AtelierPdfGenerator._();

  /// Generates a comprehensive multi-page Overall Order Details PDF covering
  /// customer info, measurements, fabric source (In-house or Customer-owned),
  /// Top/Bottom/Shawl splits, lining Yes/No + meters, garments & styles, and shawl.
  static Uint8List buildOverallDetailsPdf({
    required String brandName,
    required String orderId,
    required DateTime orderDate,
    required String orderStatusLabel,
    required CustomerModel? customer,
    required MeasurementModel? measurement,
    required FabricSource fabricSource,
    required List<SelectedFabricItem> selectedFabrics,
    required List<CustomerFabricModel> customerFabrics,
    required List<GarmentModel> garments,
    required LiningModel lining,
    required ShawlModel shawl,
    required FabricConsumptionSummary consumption,
    required BillingModel billing,
    required PaymentStatus paymentStatus,
    required String currencySymbol,
    required String assignedMaster,
    required String notes,
  }) {
    final doc = _PdfDocumentBuilder(
      title: '$brandName - Overall Order Details ($orderId)',
      subtitle:
          'Date: ${AppFormatters.date(orderDate)}  |  Status: $orderStatusLabel'
          '${assignedMaster.isNotEmpty ? '  |  Master: $assignedMaster' : ''}',
    );

    doc.addSection('1. CUSTOMER INFORMATION');
    if (customer != null) {
      doc.addKeyValue('Customer ID', customer.customerId);
      doc.addKeyValue('Customer Name', customer.name);
      doc.addKeyValue('Primary Contact', customer.primaryContact);
      if (customer.secondaryContact.isNotEmpty) {
        doc.addKeyValue('Secondary Contact', customer.secondaryContact);
      }
      if (customer.address.isNotEmpty) {
        doc.addKeyValue('Address', customer.address);
      }
    } else {
      doc.addLine('Customer not assigned.');
    }

    doc.addSection('2. MEASUREMENTS');
    if (measurement != null) {
      doc.addKeyValue(
        'Trial Sizes',
        'Top ${measurement.trialTopSize}  |  Bottom ${measurement.trialBottomSize}',
      );
      final topMap = measurement.topMeasurements.toMap();
      final pairs = <String>[
        for (final spec in TopMeasurements.specs)
          '${spec.label}: ${AppFormatters.inches(topMap[spec.key] ?? 0)}',
        'Pant Length: ${AppFormatters.inches(measurement.bottomMeasurements.pantLength)}',
        'Elastic: ${AppFormatters.inches(measurement.bottomMeasurements.elasticMeasurement)}',
        for (final cf in measurement.bottomMeasurements.customFields)
          '${cf.label}: ${AppFormatters.inches(cf.value)}',
      ];
      for (var i = 0; i < pairs.length; i += 2) {
        final left = pairs[i];
        final right = i + 1 < pairs.length ? pairs[i + 1] : '';
        doc.addLine(right.isEmpty ? left : '$left   |   $right');
      }
      if (measurement.displayNote.isNotEmpty) {
        doc.addKeyValue('Measurement Note', measurement.displayNote);
      }
    } else {
      doc.addLine('No measurement record attached.');
    }

    doc.addSection('3. FABRIC SOURCE & STOCK DETAILS');
    doc.addKeyValue('Fabric Source', fabricSource.label);
    if (fabricSource == FabricSource.inHouse) {
      if (selectedFabrics.isEmpty) {
        doc.addLine('No in-house fabrics selected.');
      } else {
        for (final item in selectedFabrics) {
          doc.addLine(
            '- ${item.fabric.fabricName} | U.No: ${item.fabric.fabricCode} (QR: ${item.fabric.qrCode})',
          );
          doc.addLine(
            '  Material Type: ${item.fabric.category} | Meters: ${AppFormatters.meters(item.totalMeters)} | Stock Available: ${AppFormatters.meters(item.fabric.stockQuantity)} | Width: ${AppFormatters.cleanNumber(item.fabric.width)} in',
          );
          if (item.fabric.isUnstitchedSalwar && item.topQuantityMeters > 0) {
            doc.addLine(
              '  3-Piece Split -> Top: ${AppFormatters.meters(item.topQuantityMeters)}, Bottom: ${AppFormatters.meters(item.bottomQuantityMeters)}, Shawl: ${AppFormatters.meters(item.additionalQuantityMeters)}',
            );
          }
          if (item.notes.isNotEmpty) {
            doc.addLine('  Notes: ${item.notes}');
          }
        }
      }
    } else {
      if (customerFabrics.isEmpty) {
        doc.addLine('No customer-owned fabric measurements recorded.');
      } else {
        for (final cf in customerFabrics) {
          doc.addKeyValue('Fabric Description', cf.fabricDescription);
          doc.addKeyValue('Material Type', cf.fabricType);
          doc.addLine(
            'Top Fabric: ${AppFormatters.meters(cf.topLength)} x ${AppFormatters.cleanNumber(cf.topWidth)} in'
            '${cf.topFabricImage.isNotEmpty ? ' (Photo: ${SampleFabricPhotoPreset.resolve(cf.topFabricImage).label})' : ''}',
          );
          doc.addLine(
            'Bottom / Pant Fabric: ${AppFormatters.meters(cf.bottomLength)} x ${AppFormatters.cleanNumber(cf.bottomWidth)} in'
            '${cf.bottomFabricImage.isNotEmpty ? ' (Photo: ${SampleFabricPhotoPreset.resolve(cf.bottomFabricImage).label})' : ''}',
          );
          if (cf.shawlLength > 0 || cf.shawlFabricImage.isNotEmpty) {
            doc.addLine(
              'Shawl Fabric: ${AppFormatters.meters(cf.shawlLength)} x ${AppFormatters.cleanNumber(cf.shawlWidth)} in'
              '${cf.shawlFabricImage.isNotEmpty ? ' (Photo: ${SampleFabricPhotoPreset.resolve(cf.shawlFabricImage).label})' : ''}',
            );
          }
          doc.addKeyValue(
            'Top Lining',
            cf.liningAvailable
                ? 'Yes (${AppFormatters.meters(cf.liningQuantity)})'
                : 'No',
          );
          doc.addKeyValue(
            'Pant Lining',
            cf.pantLiningAvailable
                ? 'Yes (${AppFormatters.meters(cf.pantLiningQuantity)})'
                : 'No',
          );
          if (cf.forTailorNotes.isNotEmpty) {
            doc.addKeyValue('For Tailor', cf.forTailorNotes);
          }
        }
      }
    }
    doc.addKeyValue(
      'Fabric Consumption',
      'Available: ${AppFormatters.meters(consumption.totalAvailable)} | Consumed: ${AppFormatters.meters(consumption.fabricConsumed)} | Remaining: ${AppFormatters.meters(consumption.remainingFabric)}',
    );

    doc.addSection('4. STYLE, GARMENTS, LINING & SHAWL');
    if (garments.isEmpty) {
      doc.addLine('No garments added.');
    } else {
      for (var i = 0; i < garments.length; i++) {
        final g = garments[i];
        doc.addLine(
          '${i + 1}. ${g.quantity}x ${g.category} - ${g.styleName} (${g.styleNumber}) | ${AppFormatters.meters(g.totalFabricRequired)}',
        );
        final styleParts = <String>[
          'Top Style: ${g.category}',
          if (g.neckNote.isNotEmpty) 'Neck: ${g.neckNote}',
          if (g.sleeveNote.isNotEmpty) 'Sleeve: ${g.sleeveNote}',
          if (g.pantType.isNotEmpty) 'Pant Type: ${g.pantType}',
          if (g.styleDescription.isNotEmpty) 'Details: ${g.styleDescription}',
        ];
        doc.addLine('   ${styleParts.join(' | ')}');
      }
    }
    doc.addKeyValue(
      'Studio Lining',
      lining.liningRequired
          ? 'Yes (${lining.liningSource.label}, ${AppFormatters.meters(lining.liningQuantity)} ${lining.liningFabricType})'
          : 'No',
    );
    if (lining.contrastLining) {
      doc.addKeyValue(
        'Contrast Lining',
        '${lining.contrastLiningType} (${AppFormatters.meters(lining.contrastLiningQuantity)})',
      );
    }
    doc.addKeyValue(
      'Shawl',
      shawl.shawlIncluded
          ? 'Yes (${shawl.shawlQuantity}x ${shawl.shawlFabric}, ${shawl.deliveryStatus.label})'
          : 'No',
    );

    doc.addSection('5. BILLING SUMMARY & NOTES');
    final sym = _safeCurrency(currencySymbol);
    doc.addKeyValue(
      'Bill Total',
      '$sym ${billing.totalAmount.toStringAsFixed(2)} (${billing.billMode.label})',
    );
    doc.addKeyValue(
      'Paid / Balance',
      'Paid: $sym ${billing.amountPaid.toStringAsFixed(2)}  |  Balance: $sym ${billing.balanceDue.toStringAsFixed(2)}  |  ${paymentStatus.label}',
    );
    if (notes.trim().isNotEmpty) {
      doc.addKeyValue('Order Notes', notes.trim());
    }

    return doc.buildBytes();
  }

  /// Generates a clean itemized Bill Invoice PDF for billing & customer receipts.
  static Uint8List buildBillPdf({
    required String brandName,
    required String orderId,
    required DateTime orderDate,
    required CustomerModel? customer,
    required FabricSource fabricSource,
    required List<SelectedFabricItem> selectedFabrics,
    required List<GarmentModel> garments,
    required LiningModel lining,
    required ShawlModel shawl,
    required BillingModel billing,
    required PaymentStatus paymentStatus,
    required String currencySymbol,
    double? totalFabricConsumed,
  }) {
    final sym = _safeCurrency(currencySymbol);
    final consumedMeters = totalFabricConsumed ??
        garments.fold<double>(0, (s, g) => s + g.totalFabricRequired);
    final doc = _PdfDocumentBuilder(
      title: '$brandName - Tax / Tailoring Bill Invoice',
      subtitle:
          'Bill Ref: $orderId  |  Date: ${AppFormatters.date(orderDate)}  |  Mode: ${billing.billMode.label}',
    );

    doc.addSection('BILLED TO');
    if (customer != null) {
      doc.addKeyValue('Customer ID', customer.customerId);
      doc.addKeyValue('Name', customer.name);
      doc.addKeyValue('Contact', customer.primaryContact);
      if (customer.address.isNotEmpty) {
        doc.addKeyValue('Address', customer.address);
      }
    } else {
      doc.addLine('Walk-in / Unassigned Customer');
    }

    doc.addSection('ITEMIZED CHARGES');
    doc.addKeyValue('Fabric Source', fabricSource.label);
    doc.addKeyValue(
      'Total Fabric Consumed',
      AppFormatters.meters(consumedMeters),
    );
    if (fabricSource == FabricSource.inHouse) {
      for (final item in selectedFabrics) {
        doc.addKeyValue(
          '${item.fabric.fabricName} (${item.fabric.fabricCode}) x ${AppFormatters.meters(item.totalMeters)}',
          '$sym ${item.totalCost.toStringAsFixed(2)}',
        );
      }
    }
    doc.addKeyValue(
      'Total Fabric Price',
      '$sym ${billing.fabricCost.toStringAsFixed(2)}',
    );
    for (final g in garments) {
      doc.addKeyValue(
        'Garment Type: ${g.category} (${g.quantity}x)',
        '$sym ${g.totalTypePrice.toStringAsFixed(2)}',
      );
      doc.addKeyValue(
        'Style Chosen: ${g.styleName} / ${g.styleNumber} (${g.quantity}x)',
        '$sym ${g.totalStylePrice.toStringAsFixed(2)}',
      );
    }
    doc.addKeyValue(
      'Price for Garment Type Chosen',
      '$sym ${billing.garmentTypeCost.toStringAsFixed(2)}',
    );
    doc.addKeyValue(
      'Price for Style Chosen',
      '$sym ${billing.styleCost.toStringAsFixed(2)}',
    );
    doc.addKeyValue(
      lining.liningRequired
          ? 'Price for Lining (${lining.liningSource.label}, ${AppFormatters.meters(lining.totalProvidedMeters)})'
          : 'Price for Lining (No Lining)',
      '$sym ${billing.liningCost.toStringAsFixed(2)}',
    );
    if (lining.liningRequired && lining.contrastLining) {
      doc.addKeyValue(
        'Contrast Lining (${lining.contrastLiningType}, ${AppFormatters.meters(lining.contrastLiningQuantity)})',
        '$sym ${billing.contrastLiningCost.toStringAsFixed(2)}',
      );
    }
    if (shawl.shawlIncluded && shawl.shawlPrice > 0) {
      doc.addKeyValue(
        'Shawl (${shawl.shawlQuantity}x ${shawl.shawlFabric})',
        '$sym ${shawl.shawlPrice.toStringAsFixed(2)}',
      );
    }
    for (final extra in billing.additionalChargeItems) {
      doc.addKeyValue(extra.label, '$sym ${extra.amount.toStringAsFixed(2)}');
    }

    doc.addSection('PAYMENT TOTALS');
    doc.addKeyValue('Subtotal', '$sym ${billing.subtotal.toStringAsFixed(2)}');
    if (billing.discount > 0) {
      doc.addKeyValue(
        'Discount',
        '- $sym ${billing.discount.toStringAsFixed(2)}',
      );
    }
    doc.addKeyValue(
      'Net Payable Total',
      '$sym ${billing.totalAmount.toStringAsFixed(2)}',
    );
    doc.addKeyValue(
      'Amount Paid',
      '$sym ${billing.amountPaid.toStringAsFixed(2)}',
    );
    doc.addKeyValue(
      'Balance Due',
      '$sym ${billing.balanceDue.toStringAsFixed(2)}',
    );
    doc.addKeyValue('Payment Status', paymentStatus.label);

    return doc.buildBytes();
  }

  static String _safeCurrency(String symbol) {
    if (symbol.contains('₹')) return 'Rs.';
    return _PdfDocumentBuilder._sanitizeAscii(symbol);
  }
}

class _PdfDocumentBuilder {
  final String title;
  final String subtitle;
  final List<List<String>> _pages = [[]];

  static const double _pageW = 595.0; // A4 width in pt
  static const double _pageH = 842.0; // A4 height in pt
  static const double _margin = 42.0;
  static const double _bottomLimit = 52.0;

  double _cursorY = _pageH - _margin;

  _PdfDocumentBuilder({
    required this.title,
    required this.subtitle,
  }) {
    _writeHeader(isFirstPage: true);
  }

  void _writeHeader({required bool isFirstPage}) {
    final ops = _pages.last;
    _cursorY = _pageH - _margin;

    // Header band text
    ops.add(
      _textOp(
        _margin,
        _cursorY,
        isFirstPage ? title : '$title (Cont.)',
        font: '/F2',
        size: 14,
      ),
    );
    _cursorY -= 17;
    if (isFirstPage && subtitle.isNotEmpty) {
      ops.add(_textOp(_margin, _cursorY, subtitle, font: '/F1', size: 9.5));
      _cursorY -= 14;
    }
    ops.add(_lineOp(_margin, _cursorY, _pageW - _margin, _cursorY));
    _cursorY -= 16;
  }

  void _ensureSpace(double needed) {
    if (_cursorY - needed < _bottomLimit) {
      _pages.add([]);
      _writeHeader(isFirstPage: false);
    }
  }

  void addSection(String heading) {
    _ensureSpace(34);
    _cursorY -= 6;
    _pages.last.add(
      _textOp(_margin, _cursorY, heading, font: '/F2', size: 11),
    );
    _cursorY -= 5;
    _pages.last.add(
      _lineOp(_margin, _cursorY, _pageW - _margin, _cursorY, gray: 0.75),
    );
    _cursorY -= 14;
  }

  void addKeyValue(String key, String value) {
    addLine('$key: $value');
  }

  void addLine(String rawText) {
    final wrapped = _wrap(_sanitizeAscii(rawText), 88);
    for (final line in wrapped) {
      _ensureSpace(15);
      _pages.last.add(_textOp(_margin, _cursorY, line, font: '/F1', size: 9.5));
      _cursorY -= 13.5;
    }
  }

  Uint8List buildBytes() {
    // Object layout:
    // 1: Catalog
    // 2: Pages
    // 3: Helvetica (/F1)
    // 4: Helvetica-Bold (/F2)
    // 5..: Page objects & Content stream objects interleaved
    final objects = <String>[];
    final pageObjNums = <int>[];

    // Placeholders for Catalog, Pages, Fonts
    objects.add('');
    objects.add('');
    objects.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>');
    objects.add('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold >>');

    for (var i = 0; i < _pages.length; i++) {
      final pageObjNum = objects.length + 1;
      final contentObjNum = objects.length + 2;
      pageObjNums.add(pageObjNum);

      final stream = _pages[i].join('\n');
      final streamBytesLen = latin1.encode(stream).length;

      objects.add(
        '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] '
        '/Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> '
        '/Contents $contentObjNum 0 R >>',
      );
      objects.add(
        '<< /Length $streamBytesLen >>\nstream\n$stream\nendstream',
      );
    }

    objects[0] = '<< /Type /Catalog /Pages 2 0 R >>';
    final kids = pageObjNums.map((n) => '$n 0 R').join(' ');
    objects[1] =
        '<< /Type /Pages /Kids [$kids] /Count ${pageObjNums.length} >>';

    final buffer = StringBuffer('%PDF-1.4\n');
    final offsets = <int>[0];
    for (var i = 0; i < objects.length; i++) {
      offsets.add(latin1.encode(buffer.toString()).length);
      buffer
        ..write('${i + 1} 0 obj\n')
        ..write(objects[i])
        ..write('\nendobj\n');
    }

    final xrefOffset = latin1.encode(buffer.toString()).length;
    buffer
      ..write('xref\n')
      ..write('0 ${objects.length + 1}\n')
      ..write('0000000000 65535 f \n');
    for (var i = 1; i < offsets.length; i++) {
      buffer.write('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
    }
    buffer
      ..write('trailer\n')
      ..write('<< /Size ${objects.length + 1} /Root 1 0 R >>\n')
      ..write('startxref\n')
      ..write('$xrefOffset\n')
      ..write('%%EOF\n');

    return Uint8List.fromList(latin1.encode(buffer.toString()));
  }

  static String _textOp(
    double x,
    double y,
    String text, {
    required String font,
    required double size,
  }) {
    final esc = _escapePdfString(_sanitizeAscii(text));
    return 'BT $font $size Tf 0 0 0 rg ${x.toStringAsFixed(1)} ${y.toStringAsFixed(1)} Td ($esc) Tj ET';
  }

  static String _lineOp(
    double x1,
    double y1,
    double x2,
    double y2, {
    double gray = 0.25,
  }) {
    return '$gray G 0.6 w ${x1.toStringAsFixed(1)} ${y1.toStringAsFixed(1)} m ${x2.toStringAsFixed(1)} ${y2.toStringAsFixed(1)} l S';
  }

  static String _escapePdfString(String input) => input
      .replaceAll('\\', '\\\\')
      .replaceAll('(', '\\(')
      .replaceAll(')', '\\)');

  static String _sanitizeAscii(String text) {
    final cleaned = text
        .replaceAll('•', '-')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('×', 'x')
        .replaceAll('₹', 'Rs.');
    final out = StringBuffer();
    for (final rune in cleaned.runes) {
      if (rune >= 32 && rune <= 126) {
        out.writeCharCode(rune);
      } else if (rune == 10 || rune == 13) {
        out.write(' ');
      }
    }
    return out.toString();
  }

  static List<String> _wrap(String text, int maxChars) {
    if (text.length <= maxChars) return [text];
    final words = text.split(' ');
    final lines = <String>[];
    var current = StringBuffer();
    for (final word in words) {
      if (current.isEmpty) {
        current.write(word);
      } else if (current.length + 1 + word.length <= maxChars) {
        current.write(' $word');
      } else {
        lines.add(current.toString());
        current = StringBuffer(word);
      }
    }
    if (current.isNotEmpty) {
      lines.add(current.toString());
    }
    return lines;
  }
}
