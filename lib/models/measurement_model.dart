/// Metadata describing a single measurement field for uniform rendering & diffing.
class MeasurementFieldSpec {
  final String key;
  final String label;
  final String section;

  const MeasurementFieldSpec({
    required this.key,
    required this.label,
    required this.section,
  });
}

/// All 23 required Top garment measurements in inches (including Elbow sleeve measurements).
class TopMeasurements {
  final double chest;
  final double waist;
  final double seat;
  final double shoulder;
  final double armholeDepth;
  final double sleeveLengthShort;
  final double sleeveLengthElbow;
  final double sleeveLengthThreeQuarter;
  final double sleeveLengthFull;
  final double sleeveCircumferenceShort;
  final double sleeveCircumferenceElbow;
  final double sleeveCircumferenceThreeQuarter;
  final double sleeveCircumferenceFull;
  final double garmentLengthShirt;
  final double garmentLengthShortKurti;
  final double garmentLengthKurti;
  final double garmentLengthMidi;
  final double garmentLengthMaxi;
  final double garmentLengthGown;
  final double kurtiSlitOpening;
  final double yokeLength;
  final double frontNeckDepth;
  final double backNeckDepth;
  final Map<String, String> fieldNotes;

  const TopMeasurements({
    required this.chest,
    required this.waist,
    required this.seat,
    required this.shoulder,
    required this.armholeDepth,
    required this.sleeveLengthShort,
    required this.sleeveLengthElbow,
    required this.sleeveLengthThreeQuarter,
    required this.sleeveLengthFull,
    required this.sleeveCircumferenceShort,
    required this.sleeveCircumferenceElbow,
    required this.sleeveCircumferenceThreeQuarter,
    required this.sleeveCircumferenceFull,
    required this.garmentLengthShirt,
    required this.garmentLengthShortKurti,
    required this.garmentLengthKurti,
    required this.garmentLengthMidi,
    required this.garmentLengthMaxi,
    required this.garmentLengthGown,
    required this.kurtiSlitOpening,
    required this.yokeLength,
    required this.frontNeckDepth,
    required this.backNeckDepth,
    this.fieldNotes = const {},
  });

  static const List<MeasurementFieldSpec> specs = [
    // Body Measurements
    MeasurementFieldSpec(key: 'chest', label: 'Chest', section: 'Body Measurements'),
    MeasurementFieldSpec(key: 'waist', label: 'Waist', section: 'Body Measurements'),
    MeasurementFieldSpec(key: 'seat', label: 'Seat', section: 'Body Measurements'),
    MeasurementFieldSpec(key: 'shoulder', label: 'Shoulder', section: 'Body Measurements'),
    MeasurementFieldSpec(key: 'armholeDepth', label: 'Armhole Depth', section: 'Body Measurements'),
    // Sleeve Measurements
    MeasurementFieldSpec(key: 'sleeveLengthShort', label: 'Short Sleeve Length', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveLengthElbow', label: 'Elbow Sleeve Length', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveLengthThreeQuarter', label: '3/4 Sleeve Length', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveLengthFull', label: 'Full Sleeve Length', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveCircumferenceShort', label: 'Short Sleeve Circumference', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveCircumferenceElbow', label: 'Elbow Sleeve Circumference', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveCircumferenceThreeQuarter', label: '3/4 Sleeve Circumference', section: 'Sleeve Measurements'),
    MeasurementFieldSpec(key: 'sleeveCircumferenceFull', label: 'Full Sleeve Circumference', section: 'Sleeve Measurements'),
    // Garment Length
    MeasurementFieldSpec(key: 'garmentLengthShirt', label: 'Shirt Length', section: 'Garment Length'),
    MeasurementFieldSpec(key: 'garmentLengthShortKurti', label: 'Short Kurti Length', section: 'Garment Length'),
    MeasurementFieldSpec(key: 'garmentLengthKurti', label: 'Kurti Length', section: 'Garment Length'),
    MeasurementFieldSpec(key: 'garmentLengthMidi', label: 'Midi Length', section: 'Garment Length'),
    MeasurementFieldSpec(key: 'garmentLengthMaxi', label: 'Maxi Length', section: 'Garment Length'),
    MeasurementFieldSpec(key: 'garmentLengthGown', label: 'Gown Length', section: 'Garment Length'),
    // Additional Measurements
    MeasurementFieldSpec(key: 'kurtiSlitOpening', label: 'Kurti Slit Opening', section: 'Additional Measurements'),
    MeasurementFieldSpec(key: 'yokeLength', label: 'Yoke Length', section: 'Additional Measurements'),
    MeasurementFieldSpec(key: 'frontNeckDepth', label: 'Front Neck Depth', section: 'Additional Measurements'),
    MeasurementFieldSpec(key: 'backNeckDepth', label: 'Back Neck Depth', section: 'Additional Measurements'),
  ];

  static const List<String> sections = [
    'Body Measurements',
    'Sleeve Measurements',
    'Garment Length',
    'Additional Measurements',
  ];

  Map<String, double> toMap() {
    return {
      'chest': chest,
      'waist': waist,
      'seat': seat,
      'shoulder': shoulder,
      'armholeDepth': armholeDepth,
      'sleeveLengthShort': sleeveLengthShort,
      'sleeveLengthElbow': sleeveLengthElbow,
      'sleeveLengthThreeQuarter': sleeveLengthThreeQuarter,
      'sleeveLengthFull': sleeveLengthFull,
      'sleeveCircumferenceShort': sleeveCircumferenceShort,
      'sleeveCircumferenceElbow': sleeveCircumferenceElbow,
      'sleeveCircumferenceThreeQuarter': sleeveCircumferenceThreeQuarter,
      'sleeveCircumferenceFull': sleeveCircumferenceFull,
      'garmentLengthShirt': garmentLengthShirt,
      'garmentLengthShortKurti': garmentLengthShortKurti,
      'garmentLengthKurti': garmentLengthKurti,
      'garmentLengthMidi': garmentLengthMidi,
      'garmentLengthMaxi': garmentLengthMaxi,
      'garmentLengthGown': garmentLengthGown,
      'kurtiSlitOpening': kurtiSlitOpening,
      'yokeLength': yokeLength,
      'frontNeckDepth': frontNeckDepth,
      'backNeckDepth': backNeckDepth,
    };
  }

  factory TopMeasurements.fromMap(
    Map<String, double> map, {
    Map<String, String> fieldNotes = const {},
  }) {
    return TopMeasurements(
      chest: map['chest'] ?? 0,
      waist: map['waist'] ?? 0,
      seat: map['seat'] ?? 0,
      shoulder: map['shoulder'] ?? 0,
      armholeDepth: map['armholeDepth'] ?? 0,
      sleeveLengthShort: map['sleeveLengthShort'] ?? 0,
      sleeveLengthElbow: map['sleeveLengthElbow'] ?? 0,
      sleeveLengthThreeQuarter: map['sleeveLengthThreeQuarter'] ?? 0,
      sleeveLengthFull: map['sleeveLengthFull'] ?? 0,
      sleeveCircumferenceShort: map['sleeveCircumferenceShort'] ?? 0,
      sleeveCircumferenceElbow: map['sleeveCircumferenceElbow'] ?? 0,
      sleeveCircumferenceThreeQuarter: map['sleeveCircumferenceThreeQuarter'] ?? 0,
      sleeveCircumferenceFull: map['sleeveCircumferenceFull'] ?? 0,
      garmentLengthShirt: map['garmentLengthShirt'] ?? 0,
      garmentLengthShortKurti: map['garmentLengthShortKurti'] ?? 0,
      garmentLengthKurti: map['garmentLengthKurti'] ?? 0,
      garmentLengthMidi: map['garmentLengthMidi'] ?? 0,
      garmentLengthMaxi: map['garmentLengthMaxi'] ?? 0,
      garmentLengthGown: map['garmentLengthGown'] ?? 0,
      kurtiSlitOpening: map['kurtiSlitOpening'] ?? 0,
      yokeLength: map['yokeLength'] ?? 0,
      frontNeckDepth: map['frontNeckDepth'] ?? 0,
      backNeckDepth: map['backNeckDepth'] ?? 0,
      fieldNotes: fieldNotes,
    );
  }

  TopMeasurements copyWith({
    double? chest,
    double? waist,
    double? seat,
    double? shoulder,
    double? armholeDepth,
    double? sleeveLengthShort,
    double? sleeveLengthElbow,
    double? sleeveLengthThreeQuarter,
    double? sleeveLengthFull,
    double? sleeveCircumferenceShort,
    double? sleeveCircumferenceElbow,
    double? sleeveCircumferenceThreeQuarter,
    double? sleeveCircumferenceFull,
    double? garmentLengthShirt,
    double? garmentLengthShortKurti,
    double? garmentLengthKurti,
    double? garmentLengthMidi,
    double? garmentLengthMaxi,
    double? garmentLengthGown,
    double? kurtiSlitOpening,
    double? yokeLength,
    double? frontNeckDepth,
    double? backNeckDepth,
    Map<String, String>? fieldNotes,
  }) {
    return TopMeasurements(
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      seat: seat ?? this.seat,
      shoulder: shoulder ?? this.shoulder,
      armholeDepth: armholeDepth ?? this.armholeDepth,
      sleeveLengthShort: sleeveLengthShort ?? this.sleeveLengthShort,
      sleeveLengthElbow: sleeveLengthElbow ?? this.sleeveLengthElbow,
      sleeveLengthThreeQuarter: sleeveLengthThreeQuarter ?? this.sleeveLengthThreeQuarter,
      sleeveLengthFull: sleeveLengthFull ?? this.sleeveLengthFull,
      sleeveCircumferenceShort: sleeveCircumferenceShort ?? this.sleeveCircumferenceShort,
      sleeveCircumferenceElbow: sleeveCircumferenceElbow ?? this.sleeveCircumferenceElbow,
      sleeveCircumferenceThreeQuarter: sleeveCircumferenceThreeQuarter ?? this.sleeveCircumferenceThreeQuarter,
      sleeveCircumferenceFull: sleeveCircumferenceFull ?? this.sleeveCircumferenceFull,
      garmentLengthShirt: garmentLengthShirt ?? this.garmentLengthShirt,
      garmentLengthShortKurti: garmentLengthShortKurti ?? this.garmentLengthShortKurti,
      garmentLengthKurti: garmentLengthKurti ?? this.garmentLengthKurti,
      garmentLengthMidi: garmentLengthMidi ?? this.garmentLengthMidi,
      garmentLengthMaxi: garmentLengthMaxi ?? this.garmentLengthMaxi,
      garmentLengthGown: garmentLengthGown ?? this.garmentLengthGown,
      kurtiSlitOpening: kurtiSlitOpening ?? this.kurtiSlitOpening,
      yokeLength: yokeLength ?? this.yokeLength,
      frontNeckDepth: frontNeckDepth ?? this.frontNeckDepth,
      backNeckDepth: backNeckDepth ?? this.backNeckDepth,
      fieldNotes: fieldNotes ?? this.fieldNotes,
    );
  }
}

/// Configurable custom field inside Bottom Measurements (e.g., Hip, Thigh, Ankle).
class CustomMeasurementField {
  final String label;
  final double value;
  final String note;

  const CustomMeasurementField({
    required this.label,
    required this.value,
    this.note = '',
  });

  CustomMeasurementField copyWith({
    String? label,
    double? value,
    String? note,
  }) {
    return CustomMeasurementField(
      label: label ?? this.label,
      value: value ?? this.value,
      note: note ?? this.note,
    );
  }
}

/// Bottom garment measurements in inches.
class BottomMeasurements {
  final double pantLength;
  final double elasticMeasurement;
  final List<CustomMeasurementField> customFields;
  final Map<String, String> fieldNotes;

  const BottomMeasurements({
    required this.pantLength,
    required this.elasticMeasurement,
    this.customFields = const [],
    this.fieldNotes = const {},
  });

  Map<String, double> toMap() {
    final map = <String, double>{
      'pantLength': pantLength,
      'elasticMeasurement': elasticMeasurement,
    };
    for (final field in customFields) {
      map['custom_${field.label}'] = field.value;
    }
    return map;
  }

  BottomMeasurements copyWith({
    double? pantLength,
    double? elasticMeasurement,
    List<CustomMeasurementField>? customFields,
    Map<String, String>? fieldNotes,
  }) {
    return BottomMeasurements(
      pantLength: pantLength ?? this.pantLength,
      elasticMeasurement: elasticMeasurement ?? this.elasticMeasurement,
      customFields: customFields ?? this.customFields,
      fieldNotes: fieldNotes ?? this.fieldNotes,
    );
  }
}

/// Versioned customer measurement record preserving first created date,
/// historical snapshots, and `(edited)` field tracking for the punched spec image.
class MeasurementModel {
  final String id;
  final String recordId;
  final String customerId;
  final String trialTopSize;
  final String trialBottomSize;
  final TopMeasurements topMeasurements;
  final BottomMeasurements bottomMeasurements;
  final DateTime firstCreatedDate;
  final DateTime measurementDate;
  final String notes;
  final bool isStandard;
  final bool isEdited;
  final Set<String> editedFields;
  final String label;

  const MeasurementModel({
    required this.id,
    required this.recordId,
    required this.customerId,
    required this.trialTopSize,
    required this.trialBottomSize,
    required this.topMeasurements,
    required this.bottomMeasurements,
    required this.measurementDate,
    DateTime? firstCreatedDate,
    this.notes = '',
    this.isStandard = true,
    this.isEdited = false,
    this.editedFields = const {},
    this.label = 'Initial Measurement',
  }) : firstCreatedDate = firstCreatedDate ?? measurementDate;

  String get displayNote {
    if (!isEdited) return notes;
    if (notes.isEmpty) return '(edited)';
    return notes.contains('(edited)') ? notes : '$notes (edited)';
  }

  MeasurementModel copyWith({
    String? id,
    String? recordId,
    String? customerId,
    String? trialTopSize,
    String? trialBottomSize,
    TopMeasurements? topMeasurements,
    BottomMeasurements? bottomMeasurements,
    DateTime? firstCreatedDate,
    DateTime? measurementDate,
    String? notes,
    bool? isStandard,
    bool? isEdited,
    Set<String>? editedFields,
    String? label,
  }) {
    return MeasurementModel(
      id: id ?? this.id,
      recordId: recordId ?? this.recordId,
      customerId: customerId ?? this.customerId,
      trialTopSize: trialTopSize ?? this.trialTopSize,
      trialBottomSize: trialBottomSize ?? this.trialBottomSize,
      topMeasurements: topMeasurements ?? this.topMeasurements,
      bottomMeasurements: bottomMeasurements ?? this.bottomMeasurements,
      firstCreatedDate: firstCreatedDate ?? this.firstCreatedDate,
      measurementDate: measurementDate ?? this.measurementDate,
      notes: notes ?? this.notes,
      isStandard: isStandard ?? this.isStandard,
      isEdited: isEdited ?? this.isEdited,
      editedFields: editedFields ?? this.editedFields,
      label: label ?? this.label,
    );
  }
}
