import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';

class Terreno {
  final String id;
  final String proprietario;
  final double area;
  final double areaConstruida;
  final String imagemUrl;
  final Color cor;
  final String descricao;
  final List<LatLng> coordenadas;

  Terreno({
    required this.id,
    required this.proprietario,
    required this.area,
    required this.areaConstruida,
    required this.imagemUrl,
    required this.cor,
    required this.descricao,
    required this.coordenadas,
  });

  factory Terreno.fromJson(Map<String, dynamic> json) {
    final properties = json['properties'] as Map<String, dynamic>;
    final geometry = json['geometry'] as Map<String, dynamic>;
    
    final String corHex = properties['cor_hex'] ?? '#000000';
    final Color cor = Color(int.parse(corHex.substring(1, 7), radix: 16) + 0xFF000000);

    final List<dynamic> rawCoordinates = geometry['coordinates'][0];
    final List<LatLng> coordenadas = rawCoordinates.map((coord) {
      return LatLng(coord[1] as double, coord[0] as double);
    }).toList();

    return Terreno(
      id: properties['id'] ?? 'N/A',
      proprietario: properties['proprietario'] ?? 'Desconhecido',
      area: (properties['area'] as num?)?.toDouble() ?? 0.0,
      areaConstruida: (properties['area_construida'] as num?)?.toDouble() ?? 0.0,
      imagemUrl: properties['imagem_url'] ?? '',
      cor: cor,
      descricao: properties['descricao'] ?? 'Sem descrição.',
      coordenadas: coordenadas,
    );
  }
}
