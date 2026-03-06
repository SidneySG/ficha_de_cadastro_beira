import 'package:flutter/material.dart';
import 'global_loading_overlay.dart';

class LoadingService {
  static final LoadingService _instance = LoadingService._internal();
  factory LoadingService() => _instance;
  LoadingService._internal();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
 

  bool _isLoading = false;

  void show(BuildContext context, {String message = "Processando, por favor aguarde..."}) {
    if (_isLoading) return;

    _isLoading = true;

    if (context != null) {
      Navigator.of(context).push(
        LoadingOverlayRoute(
          page: GlobalLoadingOverlay(message: message),
        ),
      );
    } else {
      // Em caso de falha na obtenção do contexto, logar ou lidar com o erro
      print("Erro: Contexto do Navigator não disponível para exibir o loading.");
      _isLoading = false;
    }
  }
  void hide(BuildContext context) {
    if (!_isLoading) return;


    if (context != null) {
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }
    _isLoading = false;
  }

  bool get isLoading => _isLoading;
}
