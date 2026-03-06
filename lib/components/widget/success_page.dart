import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class ConfirmationPageServices {
  Widget success(height, String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: height * 0.15,
        ),
        Image.asset(
          'lib/components/assets/icons/done_icon.png',
          height: 200,
        ),
        Text(
          title,
          style: DefaultAppTheme().descriptionSizedTextStyle(15.0),
        )
      ],
    );
  }
}
