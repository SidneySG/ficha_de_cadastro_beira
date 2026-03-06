class GeoProperties {
  final String? userId;
  final int? status;
  final int? buildingType;
  final String? validOn;
  final double area;
  final int? uploadId;
  final String? parcelNumber;
  final String? parcelPart;
  final String? talhaoNumber;
  final String? talhaoPart;
 
  final int? constructionYear;
  final String? qualityFactorLabel;
  final String? ageFactor;
  final String? locationFactor;
  final List<dynamic>? pictures;

  GeoProperties({
    this.userId,
    this.status,
    this.buildingType,
    this.validOn,
    required this.area,
    this.uploadId,
    this.parcelNumber,
    this.parcelPart,
    this.talhaoNumber,
    this.talhaoPart,
    this.constructionYear,
    this.qualityFactorLabel,
    this.ageFactor,
    this.locationFactor,
    this.pictures,
  });

  factory GeoProperties.fromJson(Map<String, dynamic> json) {
    return GeoProperties(
      userId: json['user_id'],
      status: json['status'],
      buildingType: json['building_type'],
      validOn: json['valid_on'],
      area: (json['area'] as num?)?.toDouble() ?? 0.0,
      uploadId: json['upload_id'],
      parcelNumber: json['parcel_number'],
      parcelPart: json['parcel_part'],
      talhaoNumber: json['talhao_number'],
      talhaoPart: json['talhao_part'],
      constructionYear: json['construction_year'],
      qualityFactorLabel: json['quality_factor_label'],
      ageFactor: json['age_factor'],
      locationFactor: json['location_factor'],
      pictures: json['pictures'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'user_id': userId,
      if (status != null) 'status': status,
      if (buildingType != null) 'building_type': buildingType,
      if (validOn != null) 'valid_on': validOn,
      'area': area,
      if (uploadId != null) 'upload_id': uploadId,
      if (parcelNumber != null) 'parcel_number': parcelNumber,
      if (parcelPart != null) 'parcel_part': parcelPart,
      if (talhaoNumber != null) 'talhao_number': talhaoNumber,
      if (talhaoPart != null) 'talhao_part': talhaoPart,
      if (constructionYear != null) 'construction_year': constructionYear,
      if (qualityFactorLabel != null) 'quality_factor_label': qualityFactorLabel,
      if (ageFactor != null) 'age_factor': ageFactor,
      if (locationFactor != null) 'location_factor': locationFactor,
      if (pictures != null) 'pictures': pictures,
    };
  }

  bool get isBuilding => userId != null;
  bool get isParcel => parcelNumber != null;
}