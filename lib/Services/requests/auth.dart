import 'dart:convert';

import 'package:chokwe_forms/Services/constants/application.dart';
import 'package:chokwe_forms/Settings/dio/dio_settings.dart';
import 'package:dio/dio.dart';

class AuthRequest {
  static Future<String> login(username, phoneNumber) async {
    try {
      var data = <String, dynamic>{};
      data['user_name'] = username;
      data['password'] = phoneNumber;
      data['mobile_version'] = ApplicationConstants.appVersion;
      var resp = await DioServices().dio.post('auth/login/', data: data);
      var respData = <String, dynamic>{};
      if (resp.data['status'] == 200) {
        respData['status'] = resp.statusCode;
        respData['token'] = resp.data['token'];
        respData['municipio'] = resp.data['municipio'];
        respData['user_id'] = resp.data['user_id'];
        respData['municipio_user_name'] = resp.data['municipio_user_name'];
        respData['municipio_description'] = resp.data['municipio_description'];
        respData['user_full_name'] = resp.data['user_name'];
        respData['phone_number'] = resp.data['phone_number'];
        respData['otp_sended'] = resp.data['otp_sended'];
      } else {
        respData['status'] = resp.data['status'];
        respData['error'] = resp.data['message'];
      }

      print("Validating the login response $respData");
      return jsonEncode(respData);
    } on DioError catch (e) {
      var data = <String, dynamic>{};
      // data['status'] = e.;
      // data['error'] = e.response!.data['message'];
      print("Processing the error $e");
      return jsonEncode(data);
    }
  }

  Future<String> reSendOtp(data) async {
    try {
      var resp =
          await DioServices().dio.get('v1/mobile/otp/', queryParameters: data);
      return jsonEncode(resp.data);
    } on DioError catch (e) {
      print("Error on try send otp ${e.error}");
      return '400';
    }
  }

  Future<String> sendOtpVerification(data) async {
    try {
      var resp = await DioServices().dio.post('v1/mobile/otp/', data: data);
      return jsonEncode(resp.data);
    } on DioError catch (e) {
      print("Error on try send otp ${e.error}");
      return '400';
    }
  }
}
