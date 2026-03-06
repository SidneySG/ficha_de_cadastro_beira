import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:quickalert/quickalert.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';

class CustomAlertDialog {
  sucess(context, String text) {
    return QuickAlert.show(
      context: context,
      type: QuickAlertType.success,
      title: 'Oops...',
      text: text,
      backgroundColor: Colors.green,
      titleColor: Colors.white,
      textColor: Colors.white,
    );
  }

  warning(context, String text) {
    return QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: 'Alert',
        text: text,
        // backgroundColor: Colors.yellow,
        titleColor: Colors.black,
        textColor: Colors.black,
        confirmBtnText: 'Register');
  }

  customWarning(context, String text, Function()? onConfirm) {
    return QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: 'Alert Location',
        text: text,
        // backgroundColor: Colors.yellow,
        titleColor: Colors.black,
        textColor: Colors.black,
        confirmBtnText: 'Get Location',
        confirmBtnColor: DefaultAppTheme.baseColor,
        confirmBtnTextStyle: DefaultAppTheme().descriptionSizedTextStyle(12.0),
        onConfirmBtnTap: onConfirm);
  }

  customError(context, String text, Function()? onConfirm) async {
    return QuickAlert.show(
        context: context,
        type: QuickAlertType.warning,
        title: 'Error Location',
        text: text,
        // backgroundColor: Colors.yellow,
        titleColor: Colors.black,
        textColor: Colors.black,
        confirmBtnText: 'Close',
        confirmBtnColor: DefaultAppTheme.baseColor,
        confirmBtnTextStyle: DefaultAppTheme().descriptionSizedTextStyle(12.0),
        onConfirmBtnTap: onConfirm);
  }

  error(context, String text) {
    return QuickAlert.show(
      context: context,
      type: QuickAlertType.error,
      title: 'Oops',
      text: text,
      // backgroundColor: Colors.red,
      titleColor: Colors.grey,
      textColor: Colors.grey,
    );
  }
}
