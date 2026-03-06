class FixedStoreActivityModel {
  String? id;
  String? nomeAtividade;
  String? municipioId;
  String? createAt;

  FixedStoreActivityModel(
      {this.id, this.nomeAtividade, this.municipioId, this.createAt});

  FixedStoreActivityModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nomeAtividade = json['nome_atividade'];
    municipioId = json['municipio_id'];
    createAt = json['create_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nome_atividade'] = this.nomeAtividade;
    data['municipio_id'] = this.municipioId;
    data['create_at'] = this.createAt;
    return data;
  }
}
