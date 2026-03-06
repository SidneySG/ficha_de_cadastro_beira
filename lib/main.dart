// ignore_for_file: prefer_const_constructors

import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/Settings/Routes/base_routes.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  // WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CHOKWE-APP',
      theme: DefaultAppTheme().baseConf(),
      initialRoute: '/',
      onGenerateRoute: DefaultRoutes.generateRoutes,
    );
  }
}
