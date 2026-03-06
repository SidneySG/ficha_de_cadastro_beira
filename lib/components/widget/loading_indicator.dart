import 'package:flutter/material.dart';

class LoadingIndicator {
  static Container simpleLoading({color = Colors.white}) {
    return Container(
      width: 24,
      height: 24,
      padding: const EdgeInsets.all(2.0),
      child: CircularProgressIndicator(
        color: color,
        strokeWidth: 3,
      ),
    );
  }
}
