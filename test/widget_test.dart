import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_inidhu/app/app.dart';
import 'package:studio_inidhu/app/app_state.dart';
import 'package:studio_inidhu/models/fabric_model.dart';
import 'package:studio_inidhu/models/garment_model.dart';
import 'package:studio_inidhu/models/lining_model.dart';
import 'package:studio_inidhu/models/measurement_model.dart';
import 'package:studio_inidhu/models/order_model.dart';
import 'package:studio_inidhu/models/shawl_model.dart';
import 'package:studio_inidhu/screens/dashboard/dashboard_screen.dart';
import 'package:studio_inidhu/screens/fabrics/fabric_inventory_flow_pane.dart';
import 'package:studio_inidhu/utils/atelier_pdf_generator.dart';
import 'package:studio_inidhu/utils/constants.dart';
import 'package:studio_inidhu/widgets/atelier_quick_actions.dart';
import 'package:studio_inidhu/widgets/bottom_navigation.dart';

void main() {
  group('Atelier Services & Business Logic (Empty Initial State)', () {
    test('Repositories start empty with clean initial sequential IDs', () {
      final ctrl = AtelierController();
      expect(ctrl.customerService.totalCount, 0);
      expect(ctrl.fabricService.fabrics, isEmpty);
      expect(ctrl.fabricService.swatches, isEmpty);
      expect(ctrl.orderService.orders, isEmpty);
      expect(ctrl.measurementService.allRecords, isEmpty);
      expect(ctrl.customerService.generateNextCustomerId(), 'CUS-001');
      expect(ctrl.orderService.generateNextOrderId(), 'ORD-001');
      expect(ctrl.fabricService.generateNextFabricCode(), 'FAB-001');
      expect(ctrl.measurementService.generateNextRecordId(), 'MSR-001');
      ctrl.dispose();
    });

    test('Measurement history preserves previous records without overwriting and computes diffs', () {
      final ctrl = AtelierController();
      final customer = ctrl.customerService.addCustomer(
        customerId: ctrl.customerService.generateNextCustomerId(),
        name: 'Ananya Sundaram',
        primaryContact: '+91 98401 11204',
      );
      expect(customer.customerId, 'CUS-001');

      final mTop = ctrl.measurementService.topTemplateForSize('M');
      final mBottom = ctrl.measurementService.bottomTemplateForSize('M');
      expect(TopMeasurements.specs.length, 23);
      expect(
        TopMeasurements.specs.any((s) => s.key == 'sleeveLengthElbow'),
        isTrue,
      );
      expect(
        TopMeasurements.specs.any((s) => s.key == 'sleeveCircumferenceElbow'),
        isTrue,
      );

      final first = ctrl.measurementService.saveMeasurementRecord(
        customerId: customer.customerId,
        trialTopSize: 'M',
        trialBottomSize: 'M',
        topMeasurements: mTop,
        bottomMeasurements: mBottom,
        notes: 'Initial fit',
      );

      final lTop = ctrl.measurementService.topTemplateForSize('L');
      final lBottom = ctrl.measurementService.bottomTemplateForSize('L');
      final updated = ctrl.measurementService.saveMeasurementRecord(
        customerId: customer.customerId,
        trialTopSize: 'L',
        trialBottomSize: 'L',
        topMeasurements: lTop.copyWith(chest: 39.5),
        bottomMeasurements: lBottom,
        notes: 'Updated chest for silk blouse',
      );

      final records =
          ctrl.measurementService.recordsForCustomer(customer.customerId);
      expect(records.length, 2);
      expect(records.first.id, updated.id);
      expect(records.first.isStandard, isTrue);
      expect(records.first.isEdited, isTrue);
      expect(records.first.firstCreatedDate, first.firstCreatedDate);
      expect(records.first.editedFields.contains('chest'), isTrue);
      expect(records.first.displayNote, contains('(edited)'));
      expect(records.where((r) => r.isStandard).length, 1);

      final diffs =
          ctrl.measurementService.compareRecords(records[1], records[0]);
      expect(diffs.any((d) => d.label == 'Chest' && d.hasChanged), isTrue);
      ctrl.dispose();
    });

    test('Billing math and stock validation compute exact totals', () {
      final ctrl = AtelierController();
      final fabric = ctrl.fabricService.addFabric(
        fabricName: 'Belgian Ivory Slub Linen',
        fabricCode: ctrl.fabricService.generateNextFabricCode(),
        category: 'Running Fabrics',
        length: 25.0,
        width: 58.0,
        pricePerMeter: 780,
        stockQuantity: 20.0,
        liningAvailable: true,
        description: 'Breathable Belgian linen',
        primaryColor: const Color(0xFFEAE3D5),
        accentColor: const Color(0xFFC5BCA9),
      );
      expect(ctrl.fabricService.findByCodeOrQr('QR-FAB-001')?.id, fabric.id);

      final stockOk = ctrl.fabricService.validateStock(fabric.id, 3.0);
      expect(stockOk.isValid, isTrue);

      final stockFail = ctrl.fabricService.validateStock(fabric.id, 999.0);
      expect(stockFail.isValid, isFalse);
      expect(stockFail.shortage, greaterThan(0));

      final billing = ctrl.billingService.calculateBilling(
        fabricSource: FabricSource.inHouse,
        selectedFabrics: [SelectedFabricItem(fabric: fabric, quantityMeters: 2.0)],
        garments: const [
          GarmentModel(
            id: 'g1',
            category: 'Kurti',
            styleName: 'Atract',
            styleNumber: 'CAT-KUR-01',
            quantity: 2,
            fabricRequired: 2.5,
            garmentTypePrice: 1000,
            price: 500,
          ),
        ],
        lining: const LiningModel(
          liningRequired: true,
          liningSource: LiningSource.customer,
          liningQuantity: 1.5,
          requiredLiningQuantity: 2.5,
          pricePerMeter: 120,
          allowPartBilling: true,
          partBilledLiningMeters: 1.0,
          contrastLining: true,
          contrastLiningQuantity: 0.5,
          contrastPricePerMeter: 160,
        ),
        shawl: const ShawlModel(
          shawlIncluded: true,
          shawlFabric: 'Organza',
          shawlQuantity: 1,
          shawlPrice: 1000,
        ),
        additionalChargeItems: const [
          AdditionalChargeItem(id: 'a1', label: 'Piping', amount: 200),
        ],
        discount: 160,
        amountPaid: 3000,
        billMode: BillMode.partBill,
      );

      // Fabric: 2 * 780 = 1560
      // Garment Type: 2 * 1000 = 2000; Style: 2 * 500 = 1000 -> 3000
      // Part-billed lining shortage: 1.0 * 120 = 120
      // Contrast lining: 0.5 * 160 = 80
      // Shawl: 1000
      // Addl: 200
      // Subtotal = 5960; Discount 160 -> Total = 5800
      expect(billing.garmentTypeCost, 2000);
      expect(billing.styleCost, 1000);
      expect(billing.liningCost, 120);
      expect(billing.totalAmount, 5800);
      expect(billing.billMode, BillMode.partBill);
      expect(
        ctrl.billingService.derivePaymentStatus(
          billing.totalAmount,
          billing.amountPaid,
        ),
        PaymentStatus.partiallyPaid,
      );
      ctrl.dispose();
    });

    test('Local persistence restores customers, measurements, fabrics, and settings across refresh', () {
      String? storedJson;
      final first = AtelierController(
        persistLocally: true,
        readStorage: () => storedJson,
        writeStorage: (json) => storedJson = json,
        clearStorage: () => storedJson = null,
      );

      final customer = first.customerService.addCustomer(
        customerId: 'CUS-001',
        name: 'Kalyani Devi',
        primaryContact: '9876501234',
        tailoringPreferences: 'Princess cut finish',
      );
      first.measurementService.saveMeasurementRecord(
        customerId: customer.customerId,
        trialTopSize: 'M',
        trialBottomSize: 'M',
        topMeasurements: first.measurementService.topTemplateForSize('M'),
        bottomMeasurements: first.measurementService.bottomTemplateForSize('M'),
      );
      final fabric = first.fabricService.addFabric(
        fabricName: 'Pure Linen Ivory',
        fabricCode: 'FAB-001',
        category: 'Running Fabrics',
        length: 12,
        width: 44,
        pricePerMeter: 520,
        stockQuantity: 12,
        liningAvailable: true,
        description: 'Soft breathable linen',
        primaryColor: const Color(0xFF6A1B9A),
        accentColor: const Color(0xFFBA68C8),
      );
      first.fabricService.issueSwatch(
        fabric: fabric,
        customerId: customer.customerId,
        customerName: customer.name,
      );
      first.billingService.updateSettings(atelierName: 'Studio Inidhu Couture');
      expect(storedJson, isNotNull);
      first.dispose();

      // Simulate full app reload / browser refresh into a brand-new controller.
      final reloaded = AtelierController(
        persistLocally: true,
        readStorage: () => storedJson,
        writeStorage: (json) => storedJson = json,
        clearStorage: () => storedJson = null,
      );
      expect(reloaded.customerService.customers.length, 1);
      expect(reloaded.customerService.customers.first.name, 'Kalyani Devi');
      expect(reloaded.customerService.customers.first.tailoringPreferences, 'Princess cut finish');
      expect(reloaded.measurementService.allRecords.length, 1);
      expect(reloaded.fabricService.fabrics.length, 1);
      expect(reloaded.fabricService.swatches.length, 1);
      expect(reloaded.billingService.atelierName, 'Studio Inidhu Couture');

      reloaded.clearAllData();
      expect(storedJson, isNull);
      expect(reloaded.customerService.customers, isEmpty);
      reloaded.dispose();
    });
  });

  group('Studio Inidhu UI & End-to-End Workflows (Zero Mock Data)', () {
    testWidgets('Dashboard renders empty states cleanly in light theme and tabs switch',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const StudioInidhuApp());
      await tester.pumpAndSettle();

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
      expect(scaffold.backgroundColor, AppColors.softLavender);

      expect(find.text('Welcome to'), findsOneWidget);
      expect(find.text('BOUTIQUE MANAGEMENT SYSTEM'), findsOneWidget);
      expect(find.text('Customer Stitching'), findsNothing);
      expect(find.text('This Week'), findsOneWidget);
      expect(find.text('Total Customers'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(6));
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Create\nNew Order'), findsOneWidget);
      expect(find.text('Add\nCustomer'), findsOneWidget);
      expect(find.text('Add\nFabric'), findsOneWidget);
      expect(find.text('View\nOrders'), findsOneWidget);
      expect(find.text('Recent Customers'), findsNothing);
      expect(find.text('Recent Orders'), findsNothing);

      await tester.tap(find.byKey(const Key('nav_customers')));
      await tester.pumpAndSettle();
      expect(find.text('No matching customers'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_orders')));
      await tester.pumpAndSettle();
      expect(find.text('No orders found'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_fabrics')));
      await tester.pumpAndSettle();
      expect(find.text('No matching fabrics'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_profile')));
      await tester.pumpAndSettle();
      expect(find.text('Atelier Profile'), findsOneWidget);
      expect(find.text('Clear All Data'), findsOneWidget);
    });

    testWidgets(
        'Dashboard search modal, period selector, and narrow viewport work cleanly',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final ctrl = AtelierController();
      ctrl.customerService.addCustomer(
        customerId: 'CUS-001',
        name: 'Ravi Kumar',
        primaryContact: '+91 98401 55511',
      );
      ctrl.customerService.addCustomer(
        customerId: 'CUS-002',
        name: 'Old Client',
        primaryContact: '+91 98401 55522',
      );

      await tester.pumpWidget(StudioInidhuApp(controller: ctrl));
      await tester.pumpAndSettle();

      // Switch overview period filter via dropdown chip
      await tester.tap(find.text('This Week'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('All Time').last);
      await tester.pumpAndSettle();
      expect(find.text('All Time'), findsOneWidget);

      // Global search sheet finds registered customer
      await tester.tap(find.byTooltip('Search atelier'));
      await tester.pumpAndSettle();
      expect(
        find.text('Search customers, orders, or fabric codes...'),
        findsOneWidget,
      );
      expect(find.text('Ravi Kumar'), findsWidgets);

      await tester.tap(find.text('Ravi Kumar').last);
      await tester.pumpAndSettle();
      expect(find.text('CLIENT ID CARD'), findsOneWidget);
      ctrl.dispose();
    });

    testWidgets('Tablet viewport uses NavigationRail cleanly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1024, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const StudioInidhuApp());
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets(
        'Dashboard fits all sections in a single non-scrolling viewport above bottom nav',
        (tester) async {
      for (final size in const [
        Size(360, 660),
        Size(360, 800),
        Size(390, 700),
        Size(430, 900),
      ]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(const StudioInidhuApp());
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(DashboardScreen),
            matching: find.byType(SingleChildScrollView),
          ),
          findsNothing,
          reason: 'Dashboard should not scroll at $size',
        );

        final quickActionsBottom =
            tester.getBottomLeft(find.byType(AtelierQuickActionsSection)).dy;
        final dockTop =
            tester.getTopLeft(find.byType(AtelierBottomNavigation)).dy;
        expect(
          quickActionsBottom,
          lessThanOrEqualTo(dockTop + 0.5),
          reason: 'Quick Actions dome must sit above bottom nav dock at $size',
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      }
      await tester.binding.setSurfaceSize(null);
    });

    testWidgets(
        'Customer registration flows directly into Trial Size and L-size Measurements',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(const StudioInidhuApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_customers')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();

      expect(find.text('Register Customer'), findsOneWidget);
      expect(find.text('WhatsApp Accessibility Verification'), findsOneWidget);
      expect(find.text('Send Data Form'), findsOneWidget);
      expect(find.text('Recommended'), findsNothing);
      expect(find.text('Not Verified'), findsNothing);
      expect(find.text('Verify Contact'), findsNothing);
      expect(find.text('Allow WhatsApp Communication'), findsNothing);
      expect(find.text('+91'), findsNothing);
      expect(
        tester.getTopLeft(find.text('WhatsApp Accessibility Verification')).dy,
        lessThan(tester.getTopLeft(find.text('Customer Information')).dy),
      );
      await tester.ensureVisible(find.text('CUS-001'));
      expect(find.text('CUS-001'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('CUS-001')).dy,
        lessThan(tester.getTopLeft(find.text('Customer Information')).dy),
      );

      await tester.ensureVisible(
        find.widgetWithText(TextFormField, 'Customer Name *'),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Customer Name *'),
        'Rhea Natarajan',
      );
      await tester.ensureVisible(
        find.widgetWithText(TextFormField, 'Primary Contact Number *'),
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Primary Contact Number *'),
        '98400123456789',
      );
      await tester.pump();
      expect(find.text('9840012345'), findsWidgets);
      expect(find.text('98400123456789'), findsNothing);

      await tester.tap(find.text('Save & Select Trial Sample Size'));
      await tester.pumpAndSettle();

      expect(find.text('Trial Sample Size'), findsOneWidget);
      await tester.tap(find.text('L').first);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Trial Size & Enter Measurements'));
      await tester.pumpAndSettle();

      expect(find.text('Top Measurements'), findsOneWidget);
      expect(find.text('Top L'), findsOneWidget);
      expect(find.text('Body Measurements'), findsOneWidget);

      await tester.tap(find.text('Next: Bottom Measurements'));
      await tester.pumpAndSettle();

      expect(find.text('Bottom Measurements'), findsOneWidget);
      await tester.tap(find.text('Save Complete Measurement Profile'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_home')));
      await tester.pumpAndSettle();
      expect(find.text('Total Customers'), findsOneWidget);
      expect(find.text('1'), findsWidgets);
    });

    testWidgets(
        '12-step sequential order workflow completes end-to-end starting from empty state',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final ctrl = AtelierController();
      ctrl.customerService.addCustomer(
        customerId: 'CUS-001',
        name: 'Ananya Sundaram',
        primaryContact: '+91 98401 11204',
      );
      ctrl.fabricService.addFabric(
        fabricName: 'Belgian Ivory Slub Linen',
        fabricCode: 'FAB-001',
        category: 'Running Fabrics',
        length: 25,
        width: 58,
        pricePerMeter: 780,
        stockQuantity: 20,
        liningAvailable: true,
        description: 'Organic flax linen',
        primaryColor: const Color(0xFFEAE3D5),
        accentColor: const Color(0xFFC5BCA9),
      );

      await tester.pumpWidget(StudioInidhuApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_orders')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Order'));
      await tester.pumpAndSettle();

      // Step 1: Customer
      expect(find.text('New Order • Step 1 of 12'), findsOneWidget);
      await tester.tap(find.text('CUS-001 — Ananya Sundaram'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next: Trial Size'));
      await tester.pumpAndSettle();

      // Step 2: Trial Size
      expect(find.text('New Order • Step 2 of 12'), findsOneWidget);
      await tester.tap(find.text('Next: Measurements'));
      await tester.pumpAndSettle();

      // Step 3: Measurements
      expect(find.text('New Order • Step 3 of 12'), findsOneWidget);
      await tester.tap(find.text('Next: Fabric Source'));
      await tester.pumpAndSettle();

      // Step 4: Fabric Source
      expect(find.text('New Order • Step 4 of 12'), findsOneWidget);
      await tester.tap(find.text('Next: Fabric Selection'));
      await tester.pumpAndSettle();

      // Step 5: Fabric Selection
      expect(find.text('New Order • Step 5 of 12'), findsOneWidget);
      await tester.tap(find.text('Belgian Ivory Slub Linen').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add Fabric to Order'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Next: Garment Type'));
      await tester.pumpAndSettle();

      // Step 6: Garment Type
      expect(find.text('New Order • Step 6 of 12'), findsOneWidget);
      await tester.ensureVisible(find.text('Kurti').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kurti').first);
      await tester.pumpAndSettle();

      // Step 7: Style Details
      expect(find.text('New Order • Step 7 of 12'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Style Name *'),
        'Mandarin Slit Kurti',
      );
      final addQtyBtn = find.widgetWithIcon(IconButton, Icons.add_rounded);
      await tester.ensureVisible(addQtyBtn);
      await tester.tap(addQtyBtn);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Add Garment to Order'));
      await tester.tap(find.text('Add Garment to Order'));
      await tester.pumpAndSettle();

      expect(
        find.text('Insufficient fabric quantity for the selected style.'),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Reduce Quantity'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reduce Quantity'));
      await tester.pumpAndSettle();
      expect(find.text('Fabric quantity available.'), findsOneWidget);

      await tester.tap(find.text('Next: Lining'));
      await tester.pumpAndSettle();

      // Step 8: Lining
      expect(find.text('New Order • Step 8 of 12'), findsOneWidget);
      await tester.tap(find.text('Next: Shawl'));
      await tester.pumpAndSettle();

      // Step 9: Shawl
      expect(find.text('New Order • Step 9 of 12'), findsOneWidget);
      await tester.tap(find.text('Next: Order Review'));
      await tester.pumpAndSettle();

      // Step 10: Order Review
      expect(find.text('New Order • Step 10 of 12'), findsOneWidget);
      await tester.ensureVisible(find.textContaining('Mandarin Slit Kurti'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Mandarin Slit Kurti'), findsWidgets);
      expect(find.text('Overall Details PDF'), findsOneWidget);
      expect(find.text('Bill PDF'), findsOneWidget);
      await tester.tap(find.text('Confirm & Continue to Billing'));
      await tester.pumpAndSettle();

      // Step 11: Billing
      expect(find.text('New Order • Step 11 of 12'), findsOneWidget);
      expect(find.text('Customisation Billing Sheet'), findsOneWidget);
      expect(find.text('Part Bill'), findsOneWidget);
      expect(find.text('Full Bill'), findsOneWidget);
      expect(find.text('Invoice Breakdown'), findsOneWidget);
      expect(find.text('Garment Type Price'), findsWidgets);
      expect(find.text('Style Price'), findsWidgets);
      expect(find.text('Lining Price'), findsWidgets);
      await tester.tap(find.text('Continue to Save Order'));
      await tester.pumpAndSettle();

      // Step 12: Save Order + Master Assignment
      expect(find.text('New Order • Step 12 of 12'), findsOneWidget);
      expect(find.text('Assign Master Tailor'), findsOneWidget);
      await tester.tap(find.text('Save & Place Order'));
      await tester.pumpAndSettle();

      expect(find.text('Order Saved Successfully'), findsOneWidget);
      expect(find.textContaining('ORD-001'), findsOneWidget);
      expect(find.text('Overall Details PDF'), findsOneWidget);
      expect(find.text('Bill PDF'), findsOneWidget);

      final savedOrder = ctrl.orderService.orders.first;
      final savedCustomer =
          ctrl.customerService.getByCustomerId(savedOrder.customerId);
      final detailsPdf = AtelierPdfGenerator.buildOverallDetailsPdf(
        brandName: ctrl.billingService.atelierName,
        orderId: savedOrder.orderId,
        orderDate: savedOrder.orderDate,
        orderStatusLabel: savedOrder.orderStatus.label,
        customer: savedCustomer,
        measurement: savedOrder.measurements,
        fabricSource: savedOrder.fabricSource,
        selectedFabrics: savedOrder.selectedFabrics,
        customerFabrics: savedOrder.customerFabrics,
        garments: savedOrder.garments,
        lining: savedOrder.lining,
        shawl: savedOrder.shawl,
        consumption: savedOrder.consumption,
        billing: savedOrder.billing,
        paymentStatus: savedOrder.paymentStatus,
        currencySymbol: ctrl.billingService.currencySymbol,
        assignedMaster: savedOrder.assignedMaster,
        notes: savedOrder.notes,
      );
      final billPdf = AtelierPdfGenerator.buildBillPdf(
        brandName: ctrl.billingService.atelierName,
        orderId: savedOrder.orderId,
        orderDate: savedOrder.orderDate,
        customer: savedCustomer,
        fabricSource: savedOrder.fabricSource,
        selectedFabrics: savedOrder.selectedFabrics,
        garments: savedOrder.garments,
        lining: savedOrder.lining,
        shawl: savedOrder.shawl,
        billing: savedOrder.billing,
        paymentStatus: savedOrder.paymentStatus,
        currencySymbol: ctrl.billingService.currencySymbol,
      );
      expect(String.fromCharCodes(detailsPdf.take(8)), '%PDF-1.4');
      expect(String.fromCharCodes(billPdf.take(8)), '%PDF-1.4');
      final billPdfText = String.fromCharCodes(billPdf);
      expect(billPdfText, contains('Total Fabric Consumed'));
      expect(billPdfText, contains('Total Fabric Price'));
      expect(billPdfText, contains('Price for Garment Type Chosen'));
      expect(billPdfText, contains('Price for Style Chosen'));
      expect(billPdfText, contains('Price for Lining'));
      ctrl.dispose();
    });

    testWidgets(
        'QR scanner simulation selects user-added fabric and Customer Profile tabs work',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final ctrl = AtelierController();
      ctrl.customerService.addCustomer(
        customerId: 'CUS-001',
        name: 'Ananya Sundaram',
        primaryContact: '+91 98401 11204',
      );
      final topM = ctrl.measurementService.topTemplateForSize('M');
      final botM = ctrl.measurementService.bottomTemplateForSize('M');
      ctrl.measurementService.saveMeasurementRecord(
        customerId: 'CUS-001',
        trialTopSize: 'M',
        trialBottomSize: 'M',
        topMeasurements: topM,
        bottomMeasurements: botM,
      );
      ctrl.measurementService.saveMeasurementRecord(
        customerId: 'CUS-001',
        trialTopSize: 'M',
        trialBottomSize: 'M',
        topMeasurements: topM.copyWith(chest: 37.5),
        bottomMeasurements: botM,
      );
      ctrl.fabricService.addFabric(
        fabricName: 'Belgian Ivory Slub Linen',
        fabricCode: 'FAB-001',
        category: 'Running Fabrics',
        length: 25,
        width: 58,
        pricePerMeter: 780,
        stockQuantity: 20,
        liningAvailable: true,
        description: 'Organic flax linen',
        primaryColor: const Color(0xFFEAE3D5),
        accentColor: const Color(0xFFC5BCA9),
      );

      await tester.pumpWidget(StudioInidhuApp(controller: ctrl));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('nav_fabrics')));
      await tester.pumpAndSettle();
      expect(find.text('In-House Bolts'), findsOneWidget);
      expect(find.text('Total Stock'), findsOneWidget);
      expect(find.text('Add Stock'), findsOneWidget);
      expect(find.text('Update Stock'), findsOneWidget);
      expect(find.text('Customer Fabrics'), findsNothing);
      await tester.tap(find.byIcon(Icons.qr_code_scanner_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Scan Fabric QR Code'), findsOneWidget);

      await tester.tap(find.text('Scan QR Code'));
      await tester.pump(const Duration(milliseconds: 700));
      await tester.ensureVisible(find.text('Select This Fabric'));
      await tester.pump();
      expect(find.text('Select This Fabric'), findsOneWidget);

      await tester.tap(find.text('Select This Fabric'));
      await tester.pumpAndSettle();
      expect(find.text('Atelier QR Code Tag'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav_customers')));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Ananya Sundaram').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ananya Sundaram').first);
      await tester.pumpAndSettle();

      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('CLIENT ID CARD'), findsOneWidget);
      expect(find.byTooltip('Edit customer'), findsNothing);

      // Separate Overview Edit buttons switch only their respective field sections.
      final overviewList = find.byType(ListView).first;
      await tester.dragUntilVisible(
        find.byKey(const Key('overview_edit_contact_btn')),
        overviewList,
        const Offset(0, -250),
      );
      await tester.tap(find.byKey(const Key('overview_edit_contact_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Customer Name *'), findsOneWidget);
      expect(find.text('Save Contact'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byKey(const Key('overview_edit_prefs_btn')),
        overviewList,
        const Offset(0, -250),
      );
      await tester.tap(find.byKey(const Key('overview_edit_prefs_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Tailoring Style'), findsWidgets);
      expect(find.text('Save Preferences'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.text('Full Measurements View'),
        overviewList,
        const Offset(0, -300),
      );
      expect(find.text('Full Measurements View'), findsOneWidget);
      await tester.tap(find.byKey(const Key('overview_edit_measurements_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Top Trial Size'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Save Measurements'),
        300,
        scrollable: find
            .descendant(
              of: overviewList,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(find.text('Save Measurements'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Fabrics & Swatches'),
        overviewList,
        const Offset(0, -300),
      );
      expect(find.text('Fabrics & Swatches'), findsOneWidget);
      await tester.dragUntilVisible(
        find.text('Orders & Billing Summary'),
        overviewList,
        const Offset(0, -300),
      );
      expect(find.text('Orders & Billing Summary'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_slide_menu_btn')));
      await tester.pumpAndSettle();
      expect(find.text('PROFILE SECTIONS'), findsOneWidget);
      expect(find.byKey(const Key('sidebar_section_Overview')), findsOneWidget);
      expect(
        find.byKey(const Key('sidebar_section_Measurements')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('sidebar_section_Fabric Details')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('sidebar_section_Final & PDF')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('sidebar_section_Fabric Inventory')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('sidebar_section_History')), findsOneWidget);

      await tester.tap(find.byKey(const Key('sidebar_section_Fabric Details')));
      await tester.pumpAndSettle();
      expect(find.text('Select Fabric Service'), findsOneWidget);
      expect(find.text('In-house Purchase'), findsOneWidget);
      expect(find.text('Customer Fabrics'), findsOneWidget);
      expect(find.byTooltip('Edit customer'), findsNothing);

      // Selecting In-house Purchase inside Fabric Details shows only steps 1 & 2 (no 3. Final & PDF pill).
      await tester.tap(find.text('In-house Purchase'));
      await tester.pumpAndSettle();
      expect(find.text('1. In-house Fabric'), findsOneWidget);
      expect(find.text('2. Style'), findsOneWidget);
      expect(find.text('3. Final & PDF'), findsNothing);
      expect(
        ctrl.customerService.getByCustomerId('CUS-001')?.preferredFabricSource,
        FabricSource.inHouse,
      );

      // Re-opening this customer's profile remembers the chosen fabric service without asking again.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ananya Sundaram').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile_slide_menu_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sidebar_section_Fabric Details')));
      await tester.pumpAndSettle();
      expect(find.text('Select Fabric Service'), findsNothing);
      expect(find.text('1. In-house Fabric'), findsOneWidget);

      await tester.tap(find.text('2. Style'));
      await tester.pumpAndSettle();
      expect(find.text('Next: Final Page & PDFs'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Save'),
        300,
        scrollable: find
            .descendant(
              of: find.byType(FabricInventoryFlowPane),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Save'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(ctrl.orderService.orders.length, 1);
      expect(ctrl.orderService.orders.first.billing.garmentTypeCost, greaterThan(0));
      expect(find.text('Saved Fabric & Style Details'), findsOneWidget);
      expect(find.text('Style & Garment Details'), findsOneWidget);
      expect(find.byKey(const Key('fabric_details_edit_btn')), findsOneWidget);
      await tester.tap(find.byKey(const Key('fabric_details_edit_btn')));
      await tester.pumpAndSettle();
      expect(find.text('2. Style'), findsOneWidget);

      // Leave and re-visit Customer Profile -> Fabric Details: opens in View Format, not Edit Format.
      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ananya Sundaram').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile_slide_menu_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sidebar_section_Fabric Details')));
      await tester.pumpAndSettle();
      expect(find.text('Saved Fabric & Style Details'), findsOneWidget);
      expect(find.byKey(const Key('fabric_details_edit_btn')), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_slide_menu_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sidebar_section_Final & PDF')));
      await tester.pumpAndSettle();
      expect(find.text('Final Fabric & Style Summary'), findsNothing);
      expect(find.text('Overall Details PDF'), findsOneWidget);
      expect(find.text('Bill PDF'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile_slide_menu_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sidebar_section_Fabric Inventory')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('inventory_add_own_fabric_btn')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('inventory_add_inhouse_fabric_btn')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('profile_slide_menu_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('sidebar_section_Measurements')));
      await tester.pumpAndSettle();
      expect(find.text('PUNCHED MEASUREMENT SPEC'), findsOneWidget);
      expect(find.text('(edited)'), findsWidgets);
      expect(find.text('History (2)'), findsOneWidget);

      await tester.tap(find.text('Compare'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Compare Measurements'), findsOneWidget);
      ctrl.dispose();
    });
  });
}
