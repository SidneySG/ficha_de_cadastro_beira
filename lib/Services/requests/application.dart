import 'dart:convert';

import 'package:chokwe_forms/Settings/dio/dio_settings.dart';
import 'package:dio/dio.dart';

class ApplicationRequests {
  Future<String> getAppVersion(formData) async {
    try {
      var resp =
          await DioServices().dio.post('v2/app_version/', data: formData);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      return '400';
    }
  }

  Future<String> getFormsVersion(formData) async {
    try {
      var resp =
          await DioServices().dio.post('v2/app_version/forms/', data: formData);
      return jsonEncode(resp.data);
    } on DioException catch (e) {
      return jsonEncode(e.response!.data);
    }
  }
}
