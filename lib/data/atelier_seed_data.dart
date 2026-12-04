import 'package:flutter/material.dart';
import '../models/customer_fabric_model.dart';
import '../models/fabric_model.dart';
import '../models/garment_model.dart';
import '../models/lining_model.dart';
import '../models/order_model.dart';
import '../models/shawl_model.dart';
import '../services/billing_service.dart';
import '../services/customer_service.dart';
import '../services/fabric_service.dart';
import '../services/measurement_service.dart';
import '../services/order_service.dart';

/// Populates realistic Studio Inidhu sample data when no persisted data exists.
class AtelierSeedData {
  AtelierSeedData._();

  static void seed({
    required CustomerService customerService,
    required MeasurementService measurementService,
    required FabricService fabricService,
    required OrderService orderService,
    required BillingService billingService,
    required List<MasterModel> mastersTarget,
  }) {
    if (customerService.customers.isNotEmpty ||
        fabricService.fabrics.isNotEmpty ||
        orderService.orders.isNotEmpty) {
      return;
    }

    // 1. Masters
    mastersTarget.addAll(const [
      MasterModel(
        id: 'ms_1',
        name: 'Master Selvam',
        specialty: 'Bridal & Heavy Kurti Specialist',
        phone: '9840112233',
      ),
      MasterModel(
        id: 'ms_2',
        name: 'Master Lakshmi',
        specialty: 'Anarkali, Gown & Maxi',
        phone: '9840223344',
      ),
      MasterModel(
        id: 'ms_3',
        name: 'Master Karthik',
        specialty: 'Pants, Salwar & Finishing',
        phone: '9840334455',
      ),
    ]);

    // 2. In-house Studio Fabrics
    final fab1 = fabricService.addFabric(
      fabricName: 'Belgian Ivory Slub Linen',
      fabricCode: 'FAB-001',
      category: 'Running Fabrics',
      length: 25,
      width: 58,
      pricePerMeter: 780,
      stockQuantity: 18.5,
      liningAvailable: true,
      description: 'Breathable organic flax linen ideal for kurtis & shirts.',
      primaryColor: const Color(0xFFEAE3D5),
      accentColor: const Color(0xFFC5BCA9),
      patternType: FabricPatternType.linenWeave,
    );
    final fab2 = fabricService.addFabric(
      fabricName: 'Kanchipuram Rose Tissue Silk',
      fabricCode: 'FAB-002',
      category: 'Running Fabrics',
      length: 18,
      width: 44,
      pricePerMeter: 1450,
      stockQuantity: 5.2,
      liningAvailable: true,
      description: 'Festive rose-gold tissue silk with subtle zari sheen.',
      primaryColor: const Color(0xFFD88C9A),
      accentColor: const Color(0xFFE7C178),
      patternType: FabricPatternType.silkBrocade,
    );
    final fab3 = fabricService.addFabric(
      fabricName: 'Jaipur Indigo Block Print',
      fabricCode: 'FAB-003',
      category: 'Unstitched Salwar Materials',
      length: 15,
      width: 44,
      pricePerMeter: 620,
      stockQuantity: 12.0,
      liningAvailable: false,
      description: '3-piece hand-block printed cotton salwar set.',
      primaryColor: const Color(0xFF2E476E),
      accentColor: const Color(0xFFF3EFE6),
      patternType: FabricPatternType.floralBlock,
    );
    fabricService.addFabric(
      fabricName: 'Chanderi Emerald Zari Set',
      fabricCode: 'FAB-004',
      category: 'Unstitched Salwar Materials',
      length: 12,
      width: 44,
      pricePerMeter: 1180,
      stockQuantity: 4.5,
      liningAvailable: true,
      description: 'Chanderi silk-cotton 3pc unstitched salwar with zari dupatta.',
      primaryColor: const Color(0xFF1F6E5C),
      accentColor: const Color(0xFFD9B26F),
      patternType: FabricPatternType.jamdani,
    );
    fabricService.addFabric(
      fabricName: 'Mulmul Soft Cotton Voile',
      fabricCode: 'FAB-005',
      category: 'Running Fabrics',
      length: 30,
      width: 44,
      pricePerMeter: 340,
      stockQuantity: 24.0,
      liningAvailable: true,
      description: 'Lightweight breathable lining & summer kurti cotton.',
      primaryColor: const Color(0xFFF6F2EA),
      accentColor: const Color(0xFFD8D0C2),
      patternType: FabricPatternType.solid,
    );

    // 3. Customers
    final c1 = customerService
        .addCustomer(
          customerId: 'CUS-001',
          name: 'Ananya Sundaram',
          primaryContact: '9840111204',
          secondaryContact: '9840111205',
          whatsappNumber: '9840111204',
          whatsappVerified: true,
          whatsappStatus: 'Accessible on WhatsApp',
          address: '14 Boat Club Road, RA Puram, Chennai',
          tailoringPreferences: 'Princess cut, soft cotton lining',
          liningPreferences: 'Pure Mulmul Voile',
          shawlPreferences: 'Edge pico finish',
        )
        .copyWith(preferredFabricSource: FabricSource.inHouse);
    customerService.updateCustomer(c1);

    final c2 = customerService
        .addCustomer(
          customerId: 'CUS-002',
          name: 'Meenakshi Iyer',
          primaryContact: '9840222305',
          whatsappNumber: '9840222305',
          whatsappVerified: true,
          whatsappStatus: 'Accessible on WhatsApp',
          address: '28 Race Course Road, Coimbatore',
          tailoringPreferences: 'A-line flare with deep potli buttons',
          liningPreferences: 'Crepe lining for silk',
          shawlPreferences: 'Tassels on both ends',
        )
        .copyWith(preferredFabricSource: FabricSource.customerOwned);
    customerService.updateCustomer(c2);

    final c3 = customerService
        .addCustomer(
          customerId: 'CUS-003',
          name: 'Priyadharshini K',
          primaryContact: '9840333406',
          whatsappNumber: '9840333406',
          address: '7 Anna Nagar East, Madurai',
          tailoringPreferences: 'Straight-cut kurti with side slits',
        )
        .copyWith(preferredFabricSource: FabricSource.inHouse);
    customerService.updateCustomer(c3);

    customerService.addCustomer(
      customerId: 'CUS-004',
      name: 'Divya Krishnan',
      primaryContact: '9840444507',
      whatsappNumber: '9840444507',
      address: '19 Thillai Nagar, Trichy',
    );

    // 4. Measurements (including versioned edit on CUS-001)
    final mTop = measurementService.topTemplateForSize('M');
    final mBot = measurementService.bottomTemplateForSize('M');
    measurementService.saveMeasurementRecord(
      customerId: c1.customerId,
      trialTopSize: 'M',
      trialBottomSize: 'M',
      topMeasurements: mTop,
      bottomMeasurements: mBot,
      notes: 'Initial trial fitting',
    );
    final m1Latest = measurementService.saveMeasurementRecord(
      customerId: c1.customerId,
      trialTopSize: 'M',
      trialBottomSize: 'M',
      topMeasurements: mTop.copyWith(chest: 37.5, waist: 31.0),
      bottomMeasurements: mBot.copyWith(pantLength: 38.5),
      notes: 'Relaxed chest & waist fit',
    );

    final lTop = measurementService.topTemplateForSize('L');
    final lBot = measurementService.bottomTemplateForSize('L');
    final m2 = measurementService.saveMeasurementRecord(
      customerId: c2.customerId,
      trialTopSize: 'L',
      trialBottomSize: 'L',
      topMeasurements: lTop,
      bottomMeasurements: lBot,
      notes: 'Standard L fitting',
    );

    final sTop = measurementService.topTemplateForSize('S');
    final sBot = measurementService.bottomTemplateForSize('S');
    final m3 = measurementService.saveMeasurementRecord(
      customerId: c3.customerId,
      trialTopSize: 'S',
      trialBottomSize: 'S',
      topMeasurements: sTop,
      bottomMeasurements: sBot,
    );

    // 5. Customer-Owned Fabric for CUS-002
    final cf2 = measurementService.addCustomerFabric(
      CustomerFabricModel(
        id: 'cf_seed_1',
        customerId: c2.customerId,
        fabricDescription: 'Kanchipuram Mustard Silk Set',
        fabricType: 'Pure Silk',
        topLength: 2.75,
        topWidth: 44,
        bottomLength: 2.25,
        bottomWidth: 44,
        shawlLength: 2.25,
        shawlWidth: 44,
        liningAvailable: true,
        liningQuantity: 2.5,
        pantLiningAvailable: true,
        pantLiningQuantity: 2.0,
        neckDesign: 'Sweetheart Neck with Piping',
        sleeveDesign: 'Elbow Sleeve with Border',
        pantType: 'Straight Pant',
        forTailorNotes: 'Match zari border on sleeve cuff',
      ),
    );

    // 6. Trial Swatches
    fabricService.issueSwatch(
      fabric: fab1,
      customerId: c1.customerId,
      customerName: c1.name,
      trialLengthMeters: 1.0,
      status: SwatchStatus.selected,
      notes: 'Approved ivory shade',
    );
    fabricService.issueSwatch(
      fabric: fab2,
      customerId: c3.customerId,
      customerName: c3.name,
      trialLengthMeters: 1.0,
      status: SwatchStatus.givenToCustomer,
      notes: 'Checking under daylight',
    );

    // 7. Orders (Confirmed, In Progress, Ready)
    final now = DateTime.now();
    const g1 = GarmentModel(
      id: 'g_seed_1',
      category: 'Kurti',
      styleName: 'Princess Cut Slit Kurti',
      styleNumber: 'CAT-KUR-04',
      quantity: 1,
      fabricRequired: 2.5,
      garmentTypePrice: 1150,
      price: 650,
      neckNote: 'Boat Neck',
      sleeveNote: '3/4 Sleeve',
      pantType: 'Cigarette Pant',
    );
    const l1 = LiningModel(
      liningRequired: true,
      liningSource: LiningSource.inHouse,
      liningFabricType: 'Cotton Voile',
      liningQuantity: 2.25,
    );
    const s1 = ShawlModel(
      shawlIncluded: true,
      shawlFabric: 'Ivory Organza',
      shawlPrice: 350,
      deliveryStatus: ShawlDeliveryStatus.inHouse,
    );
    final sel1 = [SelectedFabricItem(fabric: fab1, quantityMeters: 2.5)];
    final bill1 = billingService.calculateBilling(
      fabricSource: FabricSource.inHouse,
      selectedFabrics: sel1,
      garments: const [g1],
      lining: l1,
      shawl: s1,
      amountPaid: 2000,
      billMode: BillMode.partBill,
    );
    orderService.createOrder(
      OrderModel(
        id: 'o_seed_1',
        orderId: 'ORD-001',
        customerId: c1.customerId,
        customerName: c1.name,
        measurements: m1Latest,
        fabricSource: FabricSource.inHouse,
        selectedFabrics: sel1,
        garments: const [g1],
        lining: l1,
        shawl: s1,
        consumption: const FabricConsumptionSummary(
          initialAvailable: 2.5,
          fabricConsumed: 2.5,
        ),
        billing: bill1,
        orderStatus: OrderStatus.ready,
        paymentStatus: billingService.derivePaymentStatus(
          bill1.totalAmount,
          bill1.amountPaid,
        ),
        assignedMaster: 'Master Selvam',
        orderDate: now.subtract(const Duration(days: 2)),
        deliveryDate: now.add(const Duration(days: 2)),
      ),
    );
    customerService.markLatestOrder(
      c1.customerId,
      now.subtract(const Duration(days: 2)),
    );

    const g2 = GarmentModel(
      id: 'g_seed_2',
      category: 'Maxi',
      styleName: 'Pleated Festive Maxi',
      styleNumber: 'CAT-MAX-02',
      quantity: 1,
      fabricRequired: 4.0,
      garmentTypePrice: 1850,
      price: 1100,
      neckNote: 'Sweetheart Neck',
      sleeveNote: 'Elbow Sleeve',
      pantType: 'Straight Pant',
    );
    const l2 = LiningModel(
      liningRequired: true,
      liningSource: LiningSource.customer,
      liningFabricType: 'Customer Supplied',
      liningQuantity: 2.5,
      pantLiningRequired: true,
      pantLiningQuantity: 2.0,
    );
    const s2 = ShawlModel(
      shawlIncluded: true,
      shawlFabric: 'Mustard Zari Dupatta',
      shawlPrice: 250,
      deliveryStatus: ShawlDeliveryStatus.inHouse,
    );
    final bill2 = billingService.calculateBilling(
      fabricSource: FabricSource.customerOwned,
      selectedFabrics: const [],
      garments: const [g2],
      lining: l2,
      shawl: s2,
      amountPaid: 3200,
      billMode: BillMode.fullBill,
    );
    orderService.createOrder(
      OrderModel(
        id: 'o_seed_2',
        orderId: 'ORD-002',
        customerId: c2.customerId,
        customerName: c2.name,
        measurements: m2,
        fabricSource: FabricSource.customerOwned,
        customerFabrics: [cf2],
        garments: const [g2],
        lining: l2,
        shawl: s2,
        consumption: FabricConsumptionSummary(
          initialAvailable: cf2.totalFabricMeters,
          fabricConsumed: 4.0,
          returnExcessToCustomer: true,
        ),
        billing: bill2,
        orderStatus: OrderStatus.inProgress,
        paymentStatus: billingService.derivePaymentStatus(
          bill2.totalAmount,
          bill2.amountPaid,
        ),
        assignedMaster: 'Master Lakshmi',
        orderDate: now.subtract(const Duration(days: 1)),
        deliveryDate: now.add(const Duration(days: 4)),
      ),
    );
    customerService.markLatestOrder(
      c2.customerId,
      now.subtract(const Duration(days: 1)),
    );

    const g3 = GarmentModel(
      id: 'g_seed_3',
      category: 'Short Top',
      styleName: 'Indigo Collar Top',
      styleNumber: 'CAT-TOP-01',
      quantity: 1,
      fabricRequired: 2.0,
      garmentTypePrice: 850,
      price: 450,
      neckNote: 'Mandarin Collar',
      sleeveNote: 'Short Sleeve',
    );
    final sel3 = [SelectedFabricItem(fabric: fab3, quantityMeters: 2.0)];
    final bill3 = billingService.calculateBilling(
      fabricSource: FabricSource.inHouse,
      selectedFabrics: sel3,
      garments: const [g3],
      lining: const LiningModel(),
      shawl: const ShawlModel(),
    );
    orderService.createOrder(
      OrderModel(
        id: 'o_seed_3',
        orderId: 'ORD-003',
        customerId: c3.customerId,
        customerName: c3.name,
        measurements: m3,
        fabricSource: FabricSource.inHouse,
        selectedFabrics: sel3,
        garments: const [g3],
        consumption: const FabricConsumptionSummary(
          initialAvailable: 2.0,
          fabricConsumed: 2.0,
        ),
        billing: bill3,
        orderStatus: OrderStatus.confirmed,
        paymentStatus: PaymentStatus.unpaid,
        assignedMaster: 'Master Karthik',
        orderDate: now,
        deliveryDate: now.add(const Duration(days: 5)),
      ),
    );
    customerService.markLatestOrder(c3.customerId, now);
  }
}

