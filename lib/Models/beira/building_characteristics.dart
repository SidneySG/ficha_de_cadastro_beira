class Picture {
  final String id;
  final String imageUrlThumbnail;
  final String title;

  Picture({
    required this.id,
    required this.imageUrlThumbnail,
    required this.title,
  });

  factory Picture.fromJson(Map<String, dynamic> json) {
    return Picture(
      id: json['id'],
      imageUrlThumbnail: json['image_url_thumbnail'],
      title: json['title'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'image_url_thumbnail': imageUrlThumbnail,
        'title': title,
      };
}

class ParcelCharacteristics {
  final String parcelId;
  final int bairroId;
  final String bairroName;
  final int zonaId;
  final String zonaName;
  final double locationFactor;
  final String parcelNumber;
  final String parcelPart;
  final String talhaoNumber;
  final String talhaoPart;
  final double areaParcel;
  final double areaTerreno;
  final DateTime validOn;

  ParcelCharacteristics({
    required this.parcelId,
    required this.bairroId,
    required this.bairroName,
    required this.zonaId,
    required this.zonaName,
    required this.locationFactor,
    required this.parcelNumber,
    required this.parcelPart,
    required this.talhaoNumber,
    required this.talhaoPart,
    required this.areaParcel,
    required this.areaTerreno,
    required this.validOn,
  });

  factory ParcelCharacteristics.fromJson(Map<String, dynamic> json) {
    return ParcelCharacteristics(
      parcelId: json['parcel_id'],
      bairroId: json['bairro_id'],
      bairroName: json['bairro_name'],
      zonaId: json['zona_id'],
      zonaName: json['zona_name'],
      locationFactor: (json['location_factor'] as num).toDouble(),
      parcelNumber: json['parcel_number'],
      parcelPart: json['parcel_part'],
      talhaoNumber: json['talhao_number'],
      talhaoPart: json['talhao_part'],
      areaParcel: (json['area_parcel'] as num).toDouble(),
      areaTerreno: (json['area_terreno'] as num).toDouble(),
      validOn: DateTime.parse(json['valid_on']),
    );
  }

  Map<String, dynamic> toJson() => {
        'parcel_id': parcelId,
        'bairro_id': bairroId,
        'bairro_name': bairroName,
        'zona_id': zonaId,
        'zona_name': zonaName,
        'location_factor': locationFactor,
        'parcel_number': parcelNumber,
        'parcel_part': parcelPart,
        'talhao_number': talhaoNumber,
        'talhao_part': talhaoPart,
        'area_parcel': areaParcel,
        'area_terreno': areaTerreno,
        'valid_on': validOn.toIso8601String(),
      };
}

class BuildingCharacteristics {
  final String id;
  final String userId;
  final int status;
  final int buildingType;
  final DateTime validOn;
  final double area;
  final int uploadId;
  final int qualityFactor;
  final String qualityFactorLabel;
  final int constructionYear;
  final double ageFactor;
  final List<Picture> pictures;
  final ParcelCharacteristics parcel;

  BuildingCharacteristics({
    required this.id,
    required this.userId,
    required this.status,
    required this.buildingType,
    required this.validOn,
    required this.area,
    required this.uploadId,
    required this.qualityFactor,
    required this.qualityFactorLabel,
    required this.constructionYear,
    required this.ageFactor,
    required this.pictures,
    required this.parcel,
  });

  factory BuildingCharacteristics.fromJson(Map<String, dynamic> json) {
    return BuildingCharacteristics(
      id: json['id'],
      userId: json['user_id'],
      status: json['status'],
      buildingType: json['building_type'],
      validOn: DateTime.parse(json['valid_on']),
      area: (json['area'] as num).toDouble(),
      uploadId: json['upload_id'],
      qualityFactor: json['quality_factor'],
      qualityFactorLabel: json['quality_factor_label'],
      constructionYear: json['construction_year'],
      ageFactor: (json['age_factor'] as num).toDouble(),
      pictures: (json['pictures'] as List<dynamic>)
          .map((p) => Picture.fromJson(p))
          .toList(),
      parcel: ParcelCharacteristics.fromJson(json['parcel']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'status': status,
        'building_type': buildingType,
        'valid_on': validOn.toIso8601String(),
        'area': area,
        'upload_id': uploadId,
        'quality_factor': qualityFactor,
        'quality_factor_label': qualityFactorLabel,
        'construction_year': constructionYear,
        'age_factor': ageFactor,
        'pictures': pictures.map((p) => p.toJson()).toList(),
        'parcel': parcel.toJson(),
      };
}
