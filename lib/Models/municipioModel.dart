class MunicipioModel {
  String? idMunicipio;
  String? provincia;
  String? nomeMunicipio;

  MunicipioModel({this.idMunicipio, this.provincia, this.nomeMunicipio});

  MunicipioModel.fromJson(Map<String, dynamic> json) {
    idMunicipio = json['id_municipio'];
    provincia = json['provincia'];
    nomeMunicipio = json['nome_municipio'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id_municipio'] = this.idMunicipio;
    data['provincia'] = this.provincia;
    data['nome_municipio'] = this.nomeMunicipio;
    return data;
  }
}
