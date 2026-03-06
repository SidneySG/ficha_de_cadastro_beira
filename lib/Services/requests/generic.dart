import 'dart:convert';

import 'package:chokwe_forms/Models/beira/geo_models.dart';
import 'package:chokwe_forms/Models/beira/property_evaluation_models.dart';
import 'package:chokwe_forms/Settings/dio/dio_settings.dart';
import 'package:dio/dio.dart';

class GenericRequest {
  Future<Response<dynamic>> saveMatrizPredial(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/forms/matriz_predial/', data: formData);
      return resp!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!;
    }
  }

  Future<int> updateMatrizPredial(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/forms/matriz_predial/update/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<int> saveBancaFixa(formData) async {
    try {
      var resp =
          await DioServices().dio.post('v1/forms/fixed_store/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> getFormAssets() async {
    try {
      var resp = await DioServices().dio.get('v1/ai/assets/all/');
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET Assets $e");
      return '400';
    }
  }

  Future<String> getBairro(data) async {
    try {
      var resp =
          await DioServices().dio.post('v1/ai/assets/bairros/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET Assets $e");
      return '400';
    }
  }

  Future<String> getMunicipio(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/ai/assets/municipios_by_province/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET Assets $e");
      return '400';
    }
  }

  Future<String> getMercados(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/ai/assets/markets_by_municipio/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET Assets $e");
      return '400';
    }
  }

  Future<int> updatedBancaFixa(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/forms/fixed_store/update/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> getTAEAssets(formData) async {
    try {
      var resp = await DioServices().dio.post('v2/tae/assets/', data: formData);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<int> sendTAEForm(formData) async {
    try {
      var resp = await DioServices().dio.post('v2/tae/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<int> sendTransportAutomovel(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/trasport_automovel/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<int> saveGround(formData) async {
    try {
      var resp = await DioServices().dio.post('v2/ground/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> getProvinceAssets() async {
    try {
      var resp = await DioServices().dio.post('v2/province/assets/');
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<int> sendTerrenoData(data) async {
    try {
      var resp = await DioServices().dio.post('v2/terreno/mappig/', data: data);
      print("show response $resp");
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<int> sendTerrenoMaputoData(data) async {
    try {
      var resp =
          await DioServices().dio.post('v2/terreno/mappig/maputo/', data: data);
      print("show response $resp");
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> verifyPaymentPermission(data) async {
    try {
      var resp =
          await DioServices().dio.post('v2/municipio/permission/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      return jsonEncode(e.response!.data);
    }
  }

  Future<String> processPayment(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/process_payment/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<String> getOtherTaxList(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/other_tax_list/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<String> getPaymentTaxList(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/other_payment_tax_list/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<int> createPaymentTax(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/create_payment_tax/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> getFixedStoreRate(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/fixed_store_rate/', data: formData);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<String> saveIpa(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/create_ipa/', data: formData);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<int> saveFine(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/create_fine/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> getTaeActivityList(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/tae_activity_list/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET Assets $e");
      return '400';
    }
  }

  Future<int> saveMaxixeTae(formData) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/save_tae_maxixe/', data: formData);
      return resp.statusCode!;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!.statusCode!;
    }
  }

  Future<String> getTaeActivityType(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/forms/fixed_store/activity/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return jsonEncode(e.response!.data);
    }
  }

  Future<Response<dynamic>> getAdminPost(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/ai/assets/administrative_post/', data: data);
      return resp;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!;
    }
  }

  Future<Response<dynamic>> getBairroByAdminPost(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/ai/assets/bairros_by_admin_post/', data: data);
      return resp;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!;
    }
  }

  Future<Response<dynamic>> getCommunityUnity(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v1/ai/assets/community_unity/', data: data);
      return resp;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!;
    }
  }


  Future<Response<dynamic>> fetchGeoJsonProperties(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/forms/nearby_polygons/', data: data);
      return resp;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!;
    }
  }

   Future<NearbyFeaturesResponse> getNearbyFeatures(double latitude, double longitude) async {
    
    var resp = await DioServicesBeira().dio.post('v1/features/nearby/', data: {
        'latitude': latitude,
        'longitude': longitude,
      });
      
    

    if (resp.statusCode == 200) {
      print("Map response ${resp.data}");
      return NearbyFeaturesResponse.fromJson(resp.data);
    } else {
      throw Exception('Failed to load nearby features: ${resp.statusCode}');
    }
  }

  Future<void> sendGeoData(Map<String, dynamic> geoData) async {
    var resp = await DioServicesBeira().dio.post('/v1/process/geojson/', data: json.encode(geoData));
   

    if (resp.statusCode != 200) {
      throw Exception('Failed to send geo data: ${resp.statusCode}');
    }
  }


  Future<PropertyEvaluationData> getEvaluationData() async {
    return _getMockData();
    var resp = await DioServicesBeira().dio.post('v1/evaluation-options/',);

    if (resp.statusCode == 200) {
      return PropertyEvaluationData.fromJson(resp.data);
    } else {
      return _getMockData();
    }
  }

  PropertyEvaluationData _getMockData() {
    return PropertyEvaluationData(
  buildingType: [
    EvaluationOption(code: '1', value: 'Apartamento', points: '10'),
    EvaluationOption(code: '2', value: 'Flat', points: '10'),
    EvaluationOption(code: '3', value: 'Casa Geminada', points: '8'),
    EvaluationOption(code: '4', value: 'Simples', points: '8'),
    EvaluationOption(code: '5', value: 'Único', points: '8'),
    EvaluationOption(code: '6', value: 'Duplex', points: '8'),
    EvaluationOption(code: '7', value: 'Anexo', points: '8'),
    EvaluationOption(code: '8', value: 'Bangolô', points: '8'),
    EvaluationOption(code: '9', value: 'Kitnet', points: '6'),
    EvaluationOption(code: '10', value: 'Convencionais', points: '5'),
    EvaluationOption(code: '11', value: 'Bloco', points: '5'),
    EvaluationOption(code: '12', value: 'De Chapa de Zinco', points: '3'),
    EvaluationOption(code: '13', value: 'Fibro Cimento', points: '3'),
    EvaluationOption(code: '14', value: 'Losalite', points: '3'),
    EvaluationOption(code: '15', value: 'Contentor', points: '2'),
  ],

  floorsAmount: [
    EvaluationOption(code: '1', value: 'R/C', points: '1'),
    EvaluationOption(code: '2', value: '1 piso', points: '2'),
    EvaluationOption(code: '3', value: '2 pisos', points: '3'),
    EvaluationOption(code: '4', value: '> 2 pisos', points: '4'),
  ],

  wallsMaterial: [
    EvaluationOption(code: '1', value: 'Bloco de Cimento', points: '3'),
    EvaluationOption(code: '2', value: 'Tijolo', points: '3'),
    EvaluationOption(code: '3', value: 'Pedra', points: '3'),
    EvaluationOption(code: '4', value: 'Madeira', points: '2'),
    EvaluationOption(code: '5', value: 'Bambú maticado', points: '1'),
  ],

  roofMaterial: [
    EvaluationOption(code: '1', value: 'Laje', points: '4'),
    EvaluationOption(code: '2', value: 'Laje & Telhas', points: '4'),
    EvaluationOption(code: '3', value: 'Telhas', points: '3'),
    EvaluationOption(code: '4', value: 'Chapas de Losalite', points: '2'),
    EvaluationOption(code: '5', value: 'Chapas de Zinco', points: '2'),
    EvaluationOption(code: '6', value: 'Palha', points: '1'),
    EvaluationOption(code: '7', value: 'Capim', points: '1'),
  ],

  windowFramesMaterial: [
    EvaluationOption(code: '1', value: 'Moldura de alumínio', points: '3'),
    EvaluationOption(code: '2', value: 'Moldura de Ferro', points: '2'),
    EvaluationOption(code: '3', value: 'Madeira', points: '1'),
  ],

  doorMaterial: [
    EvaluationOption(code: '1', value: 'Moldura de alumínio', points: '3'),
    EvaluationOption(code: '2', value: 'Madeira', points: '2'),
    EvaluationOption(code: '3', value: 'Chapas de Zinco', points: '1'),
    EvaluationOption(code: '4', value: 'Bambú', points: '1'),
  ],

  poolPresence: [
    EvaluationOption(code: '1', value: 'Sim', points: '5'),
    EvaluationOption(code: '2', value: 'Não', points: '0'),
  ],

  coatingMaterial: [
    EvaluationOption(code: '1', value: 'Mosaico', points: '4'),
    EvaluationOption(code: '2', value: 'Pedras Laminadas', points: '4'),
    EvaluationOption(code: '3', value: 'Ladrilhos', points: '4'),
    EvaluationOption(code: '4', value: 'Tijolos Vernizados', points: '4'),
    EvaluationOption(code: '5', value: 'Pintura', points: '3'),
    EvaluationOption(code: '6', value: 'Tijolos Queimados', points: '3'),
    EvaluationOption(code: '7', value: 'Não Pintado', points: '1'),
  ],

  fenceType: [
    EvaluationOption(code: '1', value: 'Elétrica', points: '3'),
    EvaluationOption(code: '2', value: 'Vidros', points: '2'),
    EvaluationOption(code: '3', value: 'Arame farpado', points: '1'),
    EvaluationOption(code: '4', value: 'Não', points: '0'),
  ],

  fenceMaterial: [
    EvaluationOption(code: '1', value: 'Bloco de Cimento', points: '2'),
    EvaluationOption(code: '2', value: 'Tijolos', points: '2'),
    EvaluationOption(code: '3', value: 'Arbustos', points: '1'),
  ],

  verandaType: [
    EvaluationOption(code: '1', value: 'Encerrada', points: '3'),
    EvaluationOption(code: '2', value: 'Aberta', points: '2'),
    EvaluationOption(code: '3', value: 'Não', points: '0'),
  ],

  garagePresence: [
    EvaluationOption(code: '1', value: 'Sim', points: '3'),
    EvaluationOption(code: '2', value: 'Não', points: '0'),
  ],

  roadAccessibility: [
    EvaluationOption(code: '1', value: 'Fácil', points: '2'),
    EvaluationOption(code: '2', value: 'Difícil', points: '1'),
  ],

  qualityFactor: [
    QualityFactor(code: '1', value: 'Boa', multiplier: '1.20'),
    QualityFactor(code: '2', value: 'Média', multiplier: '1.00'),
    QualityFactor(code: '3', value: 'Baixa', multiplier: '0.80'),
  ],

  finalQualityRanges: [
    FinalQualityRange(code: '1', value: 'Alto', startRange: '60', endRange: '100'),
    FinalQualityRange(code: '2', value: 'Média', startRange: '31', endRange: '60'),
    FinalQualityRange(code: '3', value: 'Baixa', startRange: '0', endRange: '30'),
  ],
);

  }

  Future<Response<dynamic>> sendFeatureIpraSave(FormData featureData) async {
    try{
      var resp = await DioServicesBeira().dio.post('v1/features/save/ipra', data: featureData);
   
      return resp;
    } on DioException catch (e) {
      print('Failed to send geo data: ${e.response!.statusCode}');
      // throw Exception('Failed to send geo data: ${e.response!.statusCode}');
      return e.response!;
    }
   
  }

  Future<Response<dynamic>> validateBuildingCharacteristic(featureData) async {
    try{
      var resp = await DioServicesBeira().dio.post('v1/features/building_characteristics/validate/', data: featureData);
   
      return resp;
    } on DioException catch (e) {
      print('Failed to send geo data: ${e.response!.statusCode}');
      // throw Exception('Failed to send geo data: ${e.response!.statusCode}');
      return e.response!;
    }
  }

  Future<Response<dynamic>> getBairroZone(data) async {
    try {
      var resp = await DioServicesBeira()
          .dio
          .post('v1/bairo/get_zone/', data: data);
      return resp;
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return e.response!;
    }
  }
   
}
