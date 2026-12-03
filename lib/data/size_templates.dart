import '../models/measurement_model.dart';

/// Standard studio grading templates for predefined trial sample sizes (XS..4XL, Custom).
class SizeTemplates {
  SizeTemplates._();

  /// Returns predefined Top measurements for a trial sample size (including Elbow sleeve measurements).
  static TopMeasurements topForSize(String size) {
    final index = const {
      'XS': 0,
      'S': 1,
      'M': 2,
      'L': 3,
      'XL': 4,
      'XXL': 5,
      '3XL': 6,
      '4XL': 7,
      'Custom': 2,
    }[size] ?? 2;

    final chest = 32.0 + index * 2.0;
    final waist = 26.0 + index * 2.0;
    final seat = 35.0 + index * 2.0;
    final shoulder = 13.5 + index * 0.5;
    final armhole = 7.0 + index * 0.25;
    final sleeveCircShort = 11.0 + index * 0.6;
    final sleeveCircElbow = 10.25 + index * 0.55;
    final sleeveCircThreeQtr = 9.5 + index * 0.5;
    final sleeveCircFull = 8.0 + index * 0.4;

    return TopMeasurements(
      chest: chest,
      waist: waist,
      seat: seat,
      shoulder: shoulder,
      armholeDepth: armhole,
      sleeveLengthShort: 5.5 + (index >= 4 ? 0.5 : 0.0),
      sleeveLengthElbow: 10.5 + (index * 0.25),
      sleeveLengthThreeQuarter: 16.5 + (index * 0.25),
      sleeveLengthFull: 22.0 + (index * 0.25),
      sleeveCircumferenceShort: sleeveCircShort,
      sleeveCircumferenceElbow: sleeveCircElbow,
      sleeveCircumferenceThreeQuarter: sleeveCircThreeQtr,
      sleeveCircumferenceFull: sleeveCircFull,
      garmentLengthShirt: 26.0 + (index >= 4 ? 1.0 : 0.0),
      garmentLengthShortKurti: 30.0 + (index >= 4 ? 1.0 : 0.0),
      garmentLengthKurti: 42.0 + (index >= 5 ? 1.0 : 0.0),
      garmentLengthMidi: 46.0 + (index >= 5 ? 1.0 : 0.0),
      garmentLengthMaxi: 53.0 + (index >= 5 ? 1.0 : 0.0),
      garmentLengthGown: 56.0 + (index >= 5 ? 1.0 : 0.0),
      kurtiSlitOpening: 20.5 + (index >= 4 ? 0.5 : 0.0),
      yokeLength: 14.5 + (index * 0.25),
      frontNeckDepth: 6.5 + (index >= 4 ? 0.5 : 0.0),
      backNeckDepth: 4.5 + (index >= 4 ? 0.25 : 0.0),
    );
  }

  /// Returns predefined Bottom measurements for a trial sample size.
  static BottomMeasurements bottomForSize(String size) {
    final index = const {
      'XS': 0,
      'S': 1,
      'M': 2,
      'L': 3,
      'XL': 4,
      'XXL': 5,
      '3XL': 6,
      '4XL': 7,
      'Custom': 2,
    }[size] ?? 2;

    return BottomMeasurements(
      pantLength: 37.5 + (index >= 3 ? 1.0 : 0.0),
      elasticMeasurement: 26.0 + index * 2.0,
    );
  }
}
