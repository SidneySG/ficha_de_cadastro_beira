class BairroModel {
  String? bairroId;
  String? nomeBairro;
  String? municipioId;

  BairroModel({this.bairroId, this.nomeBairro, this.municipioId});

  BairroModel.fromJson(Map<String, dynamic> json) {
    bairroId = json['bairro_id'];
    nomeBairro = json['nome_bairro'];
    municipioId = json['municipio_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['bairro_id'] = this.bairroId;
    data['nome_bairro'] = this.nomeBairro;
    data['municipio_id'] = this.municipioId;
    return data;
  }
}
