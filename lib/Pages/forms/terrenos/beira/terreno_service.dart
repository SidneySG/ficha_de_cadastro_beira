import 'dart:convert';
import 'package:chokwe_forms/Models/beira/terreno.dart';
import 'package:flutter/services.dart' show rootBundle;

class TerrenoService {
  Future<List<Terreno>> buscarTerrenosPorLocalizacao(double latitude, double longitude) async {
    await Future.delayed(const Duration(seconds: 1));


    final String response = await rootBundle.loadString('assets/mock_geojson.json');
    final data = json.decode(response);

    if (data is Map<String, dynamic> && data.containsKey('features')) {
      final List<dynamic> features = data['features'];
      return features.map((feature) => Terreno.fromJson(feature)).toList();
    }

    return [];
  }
}
