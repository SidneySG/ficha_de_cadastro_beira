import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class CustomSnackBar {
  SnackBar errorSnackBar(message) {
    return SnackBar(
      dismissDirection: DismissDirection.down,
      backgroundColor: Colors.red,
      behavior: SnackBarBehavior.floating,
      content: Text(
        message,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  SnackBar successSnackBar(message) {
    return SnackBar(
      dismissDirection: DismissDirection.down,
      backgroundColor: DefaultAppTheme.baseColor,
      behavior: SnackBarBehavior.floating,
      content: Text(
        message,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }

  SnackBar infoSnackBar(message) {
    return SnackBar(
      dismissDirection: DismissDirection.down,
      backgroundColor: Colors.grey.shade900,
      behavior: SnackBarBehavior.floating,
      content: Text(
        message,
        style: const TextStyle(fontSize: 12),
      ),
    );
  }
}
