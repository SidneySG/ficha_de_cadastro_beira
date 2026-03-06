class ZonaBairro {
  final int id;
  final String nomeUnidade;

  ZonaBairro({
    required this.id,
    required this.nomeUnidade,
  });

  factory ZonaBairro.fromJson(Map<String, dynamic> json) {
    return ZonaBairro(
      id: int.parse(json['id'].toString()),
      nomeUnidade: json['nome_unidade'],
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome_unidade': nomeUnidade,
      };
}
