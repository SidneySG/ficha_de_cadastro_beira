class ImmobileModel {
  int? imProvincia;
  int? nir;
  int? imMunicipio;
  String? imBairro;
  String? areaTalhao;
  String? areaConstruida;
  String? dataConstrucao;
  int? contribuente;
  String? finalidade;
  int? tipo;
  String? latitude;
  String? longitude;
  String? valor;
  String? tipo_vp;

  ImmobileModel(
      {this.imProvincia,
      this.nir,
      this.imMunicipio,
      this.imBairro,
      this.areaTalhao,
      this.areaConstruida,
      this.dataConstrucao,
      this.contribuente,
      this.finalidade,
      this.tipo,
      this.latitude,
      this.longitude,
      this.valor,
      this.tipo_vp});

  ImmobileModel.fromJson(Map<String, dynamic> json) {
    imProvincia = json['im_provincia'];
    nir = json['nir'];
    imMunicipio = json['im_municipio'];
    imBairro = json['im_bairro'];
    areaTalhao = json['area_talhao'];
    areaConstruida = json['area_construida'];
    dataConstrucao = json['data_construcao'];
    contribuente = json['contribuente'];
    finalidade = json['finalidade'];
    tipo = json['tipo'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    valor = json['valor'];
    tipo_vp = json['tipo_vp'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['im_provincia'] = this.imProvincia;
    data['nir'] = this.nir;
    data['im_municipio'] = this.imMunicipio;
    data['im_bairro'] = this.imBairro;
    data['area_talhao'] = this.areaTalhao;
    data['area_construida'] = this.areaConstruida;
    data['data_construcao'] = this.dataConstrucao;
    data['contribuente'] = this.contribuente;
    data['finalidade'] = this.finalidade;
    data['tipo'] = this.tipo;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['valor'] = this.valor;
    data['tipo_vp'] = this.tipo_vp;
    return data;
  }
}
