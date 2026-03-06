class FixadStoreRateModel {
  String? id;
  String? municipio;
  String? descricao;
  String? valorBase;

  FixadStoreRateModel(
      {this.id, this.municipio, this.descricao, this.valorBase});

  FixadStoreRateModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    municipio = json['municipio'];
    descricao = json['descricao'];
    valorBase = json['valor_base'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['municipio'] = this.municipio;
    data['descricao'] = this.descricao;
    data['valor_base'] = this.valorBase;
    return data;
  }
}
