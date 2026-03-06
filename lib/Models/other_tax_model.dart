class OtherTaxModel {
  String? description;
  String? type;
  String? municipioType;

  OtherTaxModel({this.description, this.type, this.municipioType});

  OtherTaxModel.fromJson(Map<String, dynamic> json) {
    description = json['description'];
    type = json['type'];
    municipioType = json['municipio_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['description'] = this.description;
    data['type'] = this.type;
    data['municipio_type'] = this.municipioType;
    return data;
  }
}
