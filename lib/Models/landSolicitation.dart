class LandSolicitationModel {
  String? numeroPedido;
  String? contribuinteId;
  String? tipo;
  String? bairro;
  String? taxaDeslocamento;
  String? id;

  LandSolicitationModel(
      {this.numeroPedido,
      this.contribuinteId,
      this.tipo,
      this.bairro,
      this.taxaDeslocamento,
      this.id});

  LandSolicitationModel.fromJson(Map<String, dynamic> json) {
    numeroPedido = json['numero_pedido'];
    contribuinteId = json['contribuinte_id'];
    tipo = json['tipo'];
    bairro = json['bairro'];
    taxaDeslocamento = json['taxa_deslocamento'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['numero_pedido'] = this.numeroPedido;
    data['contribuinte_id'] = this.contribuinteId;
    data['tipo'] = this.tipo;
    data['bairro'] = this.bairro;
    data['taxa_deslocamento'] = this.taxaDeslocamento;
    data['id'] = this.id;
    return data;
  }
}
