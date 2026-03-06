class PropertyEvaluationData {
  final List<EvaluationOption> buildingType;
  final List<EvaluationOption> floorsAmount;
  final List<EvaluationOption> wallsMaterial;
  final List<EvaluationOption> roofMaterial;
  final List<EvaluationOption> windowFramesMaterial;
  final List<EvaluationOption> doorMaterial;
  final List<EvaluationOption> poolPresence;
  final List<EvaluationOption> coatingMaterial;
  final List<EvaluationOption> fenceType;
  final List<EvaluationOption> fenceMaterial;
  final List<EvaluationOption> verandaType;
  final List<EvaluationOption> garagePresence;
  final List<EvaluationOption> roadAccessibility;
  final List<QualityFactor> qualityFactor;
  final List<FinalQualityRange> finalQualityRanges;

  PropertyEvaluationData({
    required this.buildingType,
    required this.floorsAmount,
    required this.wallsMaterial,
    required this.roofMaterial,
    required this.windowFramesMaterial,
    required this.doorMaterial,
    required this.poolPresence,
    required this.coatingMaterial,
    required this.fenceType,
    required this.fenceMaterial,
    required this.verandaType,
    required this.garagePresence,
    required this.roadAccessibility,
    required this.qualityFactor,
    required this.finalQualityRanges,
  });

  factory PropertyEvaluationData.fromJson(Map<String, dynamic> json) {
    return PropertyEvaluationData(
      buildingType: (json['building_type'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      floorsAmount: (json['floors_amount'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      wallsMaterial: (json['walls_material'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      roofMaterial: (json['roof_material'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      windowFramesMaterial: (json['window_frames_material'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      doorMaterial: (json['door_material'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      poolPresence: (json['pool_presence'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      coatingMaterial: (json['coating_material'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      fenceType: (json['fence_type'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      fenceMaterial: (json['fence_material'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      verandaType: (json['veranda_type'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      garagePresence: (json['garage_presence'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      roadAccessibility: (json['road_accessibility'] as List)
          .map((e) => EvaluationOption.fromJson(e))
          .toList(),
      qualityFactor: (json['quality_factor'] as List)
          .map((e) => QualityFactor.fromJson(e))
          .toList(),
      finalQualityRanges: (json['final_quality_ranges'] as List)
          .map((e) => FinalQualityRange.fromJson(e))
          .toList(),
    );
  }
}

class EvaluationOption {
  final String code;
  final String value;
  final String points;

  EvaluationOption({
    required this.code,
    required this.value,
    required this.points,
  });

  factory EvaluationOption.fromJson(Map<String, dynamic> json) {
    return EvaluationOption(
      code: json['code']?.toString() ?? '',
      value: json['value'] ?? '',
      points: json['points']?.toString() ?? '0',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'value': value,
      'points': points,
    };
  }
}

class QualityFactor {
  final String code;
  final String value;
  final String multiplier;

  QualityFactor({
    required this.code,
    required this.value,
    required this.multiplier,
  });

  factory QualityFactor.fromJson(Map<String, dynamic> json) {
    return QualityFactor(
      code: json['code']?.toString() ?? '',
      value: json['value'] ?? '',
      multiplier: json['multiplier']?.toString() ?? '1.0',
    );
  }
}

class FinalQualityRange {
  final String code;
  final String value;
  final String startRange;
  final String endRange;

  FinalQualityRange({
    required this.code,
    required this.value,
    required this.startRange,
    required this.endRange,
  });

  factory FinalQualityRange.fromJson(Map<String, dynamic> json) {
    return FinalQualityRange(
      code: json['code']?.toString() ?? '',
      value: json['value'] ?? '',
      startRange: json['start_range']?.toString() ?? '0',
      endRange: json['end_range']?.toString() ?? '0',
    );
  }
}

class PropertyEvaluationForm {
  String buildingType;
  String floorsAmount;
  String wallsMaterial;
  String roofMaterial;
  String windowFramesMaterial;
  String doorMaterial;
  String poolPresence;
  String coatingMaterial;
  String fenceType;
  String fenceMaterial;
  String verandaType;
  String garagePresence;
  String roadAccessibility;
  String qualityFactor;
  String observations;

  PropertyEvaluationForm({
    this.buildingType = '',
    this.floorsAmount = '',
    this.wallsMaterial = '',
    this.roofMaterial = '',
    this.windowFramesMaterial = '',
    this.doorMaterial = '',
    this.poolPresence = '',
    this.coatingMaterial = '',
    this.fenceType = '',
    this.fenceMaterial = '',
    this.verandaType = '',
    this.garagePresence = '',
    this.roadAccessibility = '',
    this.qualityFactor = '',
    this.observations = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'building_type': buildingType,
      'floors_amount': floorsAmount,
      'walls_material': wallsMaterial,
      'roof_material': roofMaterial,
      'window_frames_material': windowFramesMaterial,
      'door_material': doorMaterial,
      'pool_presence': poolPresence,
      'coating_material': coatingMaterial,
      'fence_type': fenceType,
      'fence_material': fenceMaterial,
      'veranda_type': verandaType,
      'garage_presence': garagePresence,
      'road_accessibility': roadAccessibility,
      'quality_factor': qualityFactor,
      'observations': observations,
    };
  }
}