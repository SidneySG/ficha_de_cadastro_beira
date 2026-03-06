class PostoModel {
  final String id;
  final String nomePosto;
  final String? nomeChefePosto;
  final String municipio;
  final String? categoria;
  final String? codigo;

  PostoModel({
    required this.id,
    required this.nomePosto,
    this.nomeChefePosto,
    required this.municipio,
    this.categoria,
    this.codigo,
  });

  factory PostoModel.fromJson(Map<String, dynamic> json) {
    return PostoModel(
      id: json['id'] ?? "0",
      nomePosto: json['nome_posto'] ?? '',
      nomeChefePosto: json['nome_chefe_posto'],
      municipio: json['municipio'] ?? "0",
      categoria: json['categoria'],
      codigo: json['codigo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome_posto': nomePosto,
      'nome_chefe_posto': nomeChefePosto,
      'municipio': municipio,
      'categoria': categoria,
      'codigo': codigo,
    };
  }

  @override
  String toString() => 'PostoModel(id: $id, nomePosto: $nomePosto)';
}
