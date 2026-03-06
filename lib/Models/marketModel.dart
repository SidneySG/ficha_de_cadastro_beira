class MarktsModel {
  String? nomeMercado;

  MarktsModel({this.nomeMercado});

  MarktsModel.fromJson(Map<String, dynamic> json) {
    nomeMercado = json['nome_mercado'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['nome_mercado'] = this.nomeMercado;
    return data;
  }
}
