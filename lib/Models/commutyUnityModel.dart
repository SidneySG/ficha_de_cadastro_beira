class CommunityUnity {
  final String id;
  final String nomeUnidade;

  CommunityUnity({
    required this.id,
    required this.nomeUnidade,
  });

  factory CommunityUnity.fromJson(Map<String, dynamic> json) {
    return CommunityUnity(
      id: json['id'] ?? "",
      nomeUnidade: json['nome_unidade'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome_unidade': nomeUnidade,
    };
  }

  // Método opcional: criar lista a partir de uma lista JSON
  static List<CommunityUnity> fromJsonList(List<dynamic> list) {
    return list.map((item) => CommunityUnity.fromJson(item)).toList();
  }
}
