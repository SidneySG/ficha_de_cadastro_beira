class PaymentListTaxModel {
  String? id;
  String? idMunicipio;
  String? tipo;
  String? valorBase;
  String? descricao;
  String? rubrica;

  PaymentListTaxModel(
      {this.id,
      this.idMunicipio,
      this.tipo,
      this.valorBase,
      this.descricao,
      this.rubrica});

  PaymentListTaxModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    idMunicipio = json['id_municipio'];
    tipo = json['tipo'];
    valorBase = json['valor_base'];
    descricao = json['descricao'];
    rubrica = json['rubrica'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['id_municipio'] = this.idMunicipio;
    data['tipo'] = this.tipo;
    data['valor_base'] = this.valorBase;
    data['descricao'] = this.descricao;
    data['rubrica'] = this.rubrica;
    return data;
  }
}
