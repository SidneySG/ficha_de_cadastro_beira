class TaeActivityModel {
  String? id;
  String? nome;
  String? valorBase;

  TaeActivityModel({this.id, this.nome, this.valorBase});

  TaeActivityModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    nome = json['nome'];
    valorBase = json['valor_base'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['nome'] = this.nome;
    data['valor_base'] = this.valorBase;
    return data;
  }
}
