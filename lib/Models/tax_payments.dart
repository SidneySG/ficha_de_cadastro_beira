class TaxPaymentsModel {
  String? idMunicipio;
  String? contribuinte;
  String? referencia;
  String? idPagamento;
  String? descricao;
  num? totalPagar;

  TaxPaymentsModel(
      {this.idMunicipio,
      this.contribuinte,
      this.referencia,
      this.idPagamento,
      this.descricao,
      this.totalPagar});

  TaxPaymentsModel.fromJson(Map<String, dynamic> json) {
    idMunicipio = json['id_municipio'];
    contribuinte = json['contribuinte'];
    referencia = json['referencia'];
    idPagamento = json['id_pagamento'];
    descricao = json['descricao'];
    totalPagar = json['total_pagar'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id_municipio'] = this.idMunicipio;
    data['contribuinte'] = this.contribuinte;
    data['referencia'] = this.referencia;
    data['id_pagamento'] = this.idPagamento;
    data['descricao'] = this.descricao;
    data['total_pagar'] = this.totalPagar;
    return data;
  }
}
