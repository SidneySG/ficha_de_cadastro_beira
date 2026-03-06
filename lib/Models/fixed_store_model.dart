class FixedStoreModel {
  int? id;
  int? contribuente;
  String? mercado;
  int? municipioCode;
  String? municipio;
  String? referencia;
  String? endereco;

  FixedStoreModel(
      {this.contribuente, this.mercado, this.municipioCode, this.municipio});

  FixedStoreModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    contribuente = json['contribuinte'];
    mercado = json['mercado'];
    municipioCode = json['municipio_code'];
    municipio = json['municipio'];
    referencia = json['referencia'];
    endereco = json['endereco'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['contribuinte'] = this.contribuente;
    data['mercado'] = this.mercado;
    data['municipio_code'] = this.municipioCode;
    data['municipio'] = this.municipio;
    data['referencia'] = this.referencia;
    data['endereco'] = this.endereco;
    return data;
  }
}
