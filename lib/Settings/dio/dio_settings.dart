import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Settings/global/urls.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DioServices {
  final dio = createDio();
  final urlDio = Dio(BaseOptions(baseUrl: GlobalUrl.url));

  DioServices._internal();

  static final _single = DioServices._internal();

  factory DioServices() => _single;

  static Dio createDio() {
    var dio = Dio(BaseOptions(
      baseUrl: GlobalUrl.url,
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 65),
    ));

    dio.interceptors.addAll({
      AppInterceptors(dio),
    });
    return dio;
  }
}


class DioServicesBeira {
  final dio = createDio();
  final urlDio = Dio(BaseOptions(baseUrl: GlobalUrl.urlBeira));

  DioServicesBeira._internal();

  static final _single = DioServicesBeira._internal();

  factory DioServicesBeira() => _single;

  static Dio createDio() {
    var dio = Dio(BaseOptions(
      baseUrl: GlobalUrl.urlBeira,
      receiveTimeout: const Duration(seconds: 120),
      sendTimeout: const Duration(seconds: 65),
    ));

    dio.interceptors.addAll({
      AppInterceptors(dio),
    });
    return dio;
  }
}

class AppInterceptors extends Interceptor {
  final Dio dio;

  AppInterceptors(this.dio);

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
    var token = await sharedPreferences.getString(PreferencesKeys.token);
    if (token != null) {
      options.headers['content-type'] = 'application/json';
      options.headers['Accept'] = 'application/json';
      options.headers['Authorization'] = 'Token $token';
    } else {
      options.headers['content-type'] = 'application/json';
      options.headers['Accept'] = 'application/json';
    }

    // options.headers['content-type'] = 'application/json';
    options.headers['content-type'] = 'application/x-www-form-urlencoded';
    // options.headers['grant_type'] = 'client_credentials';
    // options.headers["Content-Type"] = "multipart/form-data";
    return handler.next(options);
  }

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
        {
          print("Conection TimeOut ${err.error}");
          // RedirectError.errorNoInterntConnection();
        }
        break;
      case DioExceptionType.receiveTimeout:
        {
          // RedirectError.errorNoServerConnection();
          print("Recive Conection TimeOut ${err.error}");
        }
        break;
      case DioExceptionType.sendTimeout:
        {
          // RedirectError.errorNoInterntConnection();
          print("Send Conection TimeOut ${err.error}");
        }
        break;
      case DioExceptionType.cancel:
        {
          print("Cancel Erro ${err.error}");
        }
        break;
      case DioExceptionType.connectionError:
        {
          // RedirectError.errorNoServerConnection();
          print("Send Conection Erorr ${err.error}");
        }
        break;
      case DioExceptionType.badCertificate:
        {
          // RedirectError.errorUnexpected();
          print("Send Bad Certificate ${err.error}");
        }
        break;
      case DioExceptionType.badResponse:
        print("Response Erro ${err.error}");
        print("Response content on error ${err.response}");
        return handler.next(err);

      case DioExceptionType.unknown:
        {
          // RedirectError.errorUnexpected();
          print("Other Erro ${err.error}");
        }
        break;
    }

    print("Final Intersept error");
    // return err.response;
    super.onError(err, handler);
  }
}
