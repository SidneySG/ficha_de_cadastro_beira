import 'dart:convert';

import 'package:chokwe_forms/Settings/dio/dio_settings.dart';
import 'package:dio/dio.dart';

class NicRequests {
  Future<String> verify(
      nic, phoneNumber, agenteMunicipio, isFixedStoreValidate) async {
    var data = <String, dynamic>{};
    data['nic_number'] = nic;
    data['phone_number'] = phoneNumber;
    data['municipio_id'] = agenteMunicipio;
    data['is_fixed_store'] = '$isFixedStoreValidate';
    try {
      var resp = await DioServices().dio.get('v2/nic/', queryParameters: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<String> getImmobileList(phoneNumber) async {
    var data = <String, dynamic>{};
    data['phone_number'] = phoneNumber;
    try {
      var resp = await DioServices()
          .dio
          .get('v1/forms/matriz_predial/', queryParameters: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<String> getFixedStoreList(phoneNumber) async {
    var data = <String, dynamic>{};
    data['phone_number'] = phoneNumber;
    try {
      var resp = await DioServices()
          .dio
          .get('v1/forms/fixed_store/', queryParameters: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<String> register(firstName, lastName, phoneNumber, municipio, bairro,
      companyName, accountType, address, phoneOptional, fixedPhone) async {
    var data = <String, dynamic>{};
    data['phone_number'] = phoneNumber;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['municipio'] = municipio;
    data['bairro'] = bairro;
    data['company_name'] = companyName;
    data['account_type'] = accountType;
    data['tell_fixo'] = fixedPhone;
    data['tell_optional'] = phoneOptional;
    data['endereco'] = address;
    try {
      var resp = await DioServices().dio.post('v2/nic/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<String> getLandSolicitations(nic, agente) async {
    var data = <String, dynamic>{};
    data['nic'] = nic;
    data['user_id'] = agente;
    try {
      var resp = await DioServices()
          .dio
          .get('v2/terreno/solicitations/', queryParameters: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<String> verifyLandSolicitations(pedidoID) async {
    var data = <String, dynamic>{};
    data['pedido_id'] = pedidoID;
    try {
      var resp =
          await DioServices().dio.post('v2/terreno/solicitations/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }

  Future<String> verifyAndGetPaymentDetails(data) async {
    try {
      var resp = await DioServices()
          .dio
          .post('v2/municipio/verify_payments/', data: data);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      print("WE HAVE ERROR ON GET NIC VALIDATION $e ");
      return '400';
    }
  }
}
