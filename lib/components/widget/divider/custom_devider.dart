import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';

class CustomDivider {
  Row iconDivider(icon) {
    return Row(children: <Widget>[
      Expanded(
        child: Container(
            margin: const EdgeInsets.only(left: 10.0, right: 20.0),
            child: const Divider(
                // color: Colors.black,
                // height: 36,
                )),
      ),
      Icon(icon, color: DefaultAppTheme.iconFieldIconColor),
      Expanded(
        child: Container(
            margin: const EdgeInsets.only(left: 20.0, right: 10.0),
            child: const Divider(
                // color: Colors.black,
                // height: 36,
                )),
      ),
    ]);
  }

  Row textDivider(text) {
    return Row(children: <Widget>[
      Expanded(
        child: Container(
            margin: const EdgeInsets.only(left: 10.0, right: 20.0),
            child: const Divider(
                // color: Colors.black,
                // height: 36,
                )),
      ),
      Text(
        text,
        style: DefaultAppTheme().formTextLabelStyle(),
      ),
      Expanded(
        child: Container(
            margin: const EdgeInsets.only(left: 20.0, right: 10.0),
            child: const Divider(
                // color: Colors.black,
                // height: 36,
                )),
      ),
    ]);
  }
}
