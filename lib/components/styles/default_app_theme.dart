import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:flutter/material.dart';

class DefaultAppTheme {
  static Color baseColor = const Color(0xff77C66E);
  static Color baseOpacityColor = const Color(0xffc8ffc2);
  static const Color accentColor = Color(0xFF64B5F6);
  // static Color baseColor = const Color(0xffc9fec3);
  static Color btnCustomColor = const Color(0xffda9a10);
  static Color bgColorPages = const Color(0xfff5f5f4);
  static Color bgFormColorContainer = const Color(0xffffffff);
  static Color titleTextColor = const Color(0xff807f7f);
  static Color titleTextLinkColor = const Color(0xff94c8fc);
  static Color titleRedTextColor = Color.fromARGB(255, 255, 112, 112);
  static Color labelTextColor = const Color(0xffa0a0a0);
  static Color bgErrorColorContainer = Color.fromARGB(255, 255, 234, 234);
  static Color immobileBoxColor =
      Color(0xffBFBFBF); // BFBFBF second option color BFBFBF
  static Color loadingContainerColor =
      Color.fromARGB(255, 233, 233, 233); // BFBFBF second option color BFBFBF
  static Color loadingContainer1Color = Color.fromARGB(255, 172, 172, 172);
  static Color bgDescriptionContainerColor = Color.fromRGBO(235, 255, 233, 1);
  static Color iconFieldIconColor = const Color(0xffb0b0b0);
  static Color inputTextColor = const Color(0xff000000);
  static Color blackDescriptionTextColor = Color.fromARGB(255, 56, 56, 56);
  static Color bgInputColor = const Color(0xfff6f6f6);
  static Color checkOutTextColor = const Color(0xff717171);
  static Color checkOutTextTitleColor = const Color(0xff4f4c4d);
  static Color checkOutTextTitlePymentMethodColor = const Color(0xff505050);
  static Color checkOutPersonCardColor = const Color(0xfff7f7f7);
  static Color paymentDetailContainerBgColor = const Color(0xfff6f6f6);
  static Color paymentDetailContainerBorderColor = const Color(0xffe7e7e7);

  ThemeData baseConf() {
    return ThemeData(fontFamily: 'Raleway');
  }

  TextStyle titleTextStyle() {
    return const TextStyle(fontSize: 13, fontWeight: FontWeight.bold);
  }

  TextStyle buttonTextStyle() {
    return TextStyle(color: bgDescriptionContainerColor, fontSize: 12);
  }

  TextStyle titleTextSizedStyle(size) {
    return TextStyle(fontSize: size, fontWeight: FontWeight.bold);
  }

  TextStyle customTitleTextSizedStyle(size) {
    return TextStyle(fontSize: size, fontWeight: FontWeight.w400);
  }

  TextStyle titleTextStyleSized(size) {
    return TextStyle(fontSize: size, fontWeight: FontWeight.bold);
  }

  TextStyle formTitleTextStyle() {
    return const TextStyle(fontSize: 15, fontWeight: FontWeight.bold);
  }

  TextStyle formLoginTitleTextStyle() {
    return const TextStyle(fontSize: 25, fontWeight: FontWeight.bold);
  }

  TextStyle formTextLabelStyle() {
    return TextStyle(
        fontSize: 12.0, color: labelTextColor, fontWeight: FontWeight.w700);
  }

  TextStyle formTextLabelSizedStyle(size) {
    return TextStyle(
        fontSize: size, color: labelTextColor, fontWeight: FontWeight.w700);
  }

  TextStyle checkOutTextLabelSizedStyle(size) {
    return TextStyle(
        fontSize: size, color: checkOutTextColor, fontWeight: FontWeight.w500);
  }

  TextStyle checkOutTextPaymentMethodSizedStyle(size) {
    return TextStyle(
        fontSize: size,
        color: checkOutTextTitlePymentMethodColor,
        fontWeight: FontWeight.w700);
  }

  TextStyle checkOutTextLabelSizedTitleStyle(size) {
    return TextStyle(
        fontSize: size,
        color: checkOutTextTitleColor,
        fontWeight: FontWeight.w600);
  }

  TextStyle formInputTextStyle() {
    return TextStyle(
        fontSize: 12.0, color: iconFieldIconColor, fontWeight: FontWeight.w400);
  }

  TextStyle formInputTextLinkStyle() {
    return TextStyle(
      fontSize: 13.0,
      color: inputTextColor,
      fontWeight: FontWeight.bold,
      decoration: TextDecoration.underline,
    );
  }

  TextStyle formInputTextSizedStyle(size) {
    return TextStyle(
      fontSize: size,
      color: inputTextColor,
      fontWeight: FontWeight.w500,
    );
  }

  TextStyle redTextSizedStyle(size) {
    return TextStyle(
      fontSize: size,
      color: titleRedTextColor,
      fontWeight: FontWeight.w500,
    );
  }

  TextStyle formInputTextTitleLinkStyle() {
    return TextStyle(
      fontSize: 17.0,
      color: inputTextColor,
      fontWeight: FontWeight.bold,
    );
  }

  TextStyle descriptionTextStyle() {
    return TextStyle(
        fontSize: 10.0, color: labelTextColor, fontWeight: FontWeight.w700);
  }

  TextStyle descriptionSizedTextStyle(size) {
    return TextStyle(
        fontSize: size, color: labelTextColor, fontWeight: FontWeight.w700);
  }

  TextStyle descriptionSizedCustomTextStyle(size, color) {
    return TextStyle(fontSize: size, color: color, fontWeight: FontWeight.w400);
  }

  TextStyle descriptionSizedTextStyleBlack(size) {
    return TextStyle(
        fontSize: size,
        color: blackDescriptionTextColor,
        fontWeight: FontWeight.w700);
  }

  TextStyle descriptionSizedTextWhiteStyle(size) {
    return TextStyle(
        fontSize: size, color: Colors.white, fontWeight: FontWeight.w700);
  }

  TextStyle errorDescriptionSizedTextStyle(size) {
    return TextStyle(
        fontSize: size, color: Colors.red, fontWeight: FontWeight.w400);
  }

  TextStyle sucessDescriptionSizedTextStyle(size) {
    return TextStyle(
        fontSize: size, color: Colors.green, fontWeight: FontWeight.w700);
  }

  ThemeData steperDefaultTheme(context) {
    return ThemeData(
      // canvasColor: Colors.yellow,
      colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: iconFieldIconColor,
            // background: Colors.red,
            secondary: Colors.green,
          ),
    );
  }

  ButtonStyle buttonStyle() {
    return ButtonStyle(
      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
      ),
      minimumSize: MaterialStateProperty.all(Size(40, 30)),
      backgroundColor: MaterialStateProperty.all(baseColor),
      shadowColor: MaterialStateProperty.all(
        Colors.black26,
      ),
    );
  }

  ButtonStyle buttonFormStyle({loading = false}) {
    return ButtonStyle(
      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      minimumSize: MaterialStateProperty.all(Size(40, 30)),
      backgroundColor:
          MaterialStateProperty.all(loading ? Colors.grey : baseColor),
      shadowColor: MaterialStateProperty.all(
        Colors.black26,
      ),
    );
  }

  ButtonStyle buttonFormUploadStyle() {
    return ButtonStyle(
      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      minimumSize: MaterialStateProperty.all(Size(40, 30)),
      backgroundColor: MaterialStateProperty.all(labelTextColor),
      shadowColor: MaterialStateProperty.all(
        Colors.black26,
      ),
    );
  }

  ButtonStyle buttonCustomStyle() {
    return ButtonStyle(
      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      minimumSize: MaterialStateProperty.all(Size(40, 30)),
      backgroundColor: MaterialStateProperty.all(titleTextLinkColor),
      shadowColor: MaterialStateProperty.all(
        Colors.black26,
      ),
    );
  }

  ButtonStyle customButtonFormStyle() {
    return ButtonStyle(
      shape: MaterialStateProperty.all<RoundedRectangleBorder>(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      minimumSize: MaterialStateProperty.all(Size(40, 30)),
      backgroundColor: MaterialStateProperty.all(bgColorPages),
      shadowColor: MaterialStateProperty.all(
        Colors.transparent,
      ),
    );
  }

  BoxDecoration formContainerStyle() {
    return BoxDecoration(
        color: bgFormColorContainer,
        borderRadius: BorderRadius.all(Radius.circular(10)));
  }

  BoxDecoration descriptionContainerStyle() {
    return BoxDecoration(
        color: baseColor, borderRadius: BorderRadius.all(Radius.circular(10)));
  }

  BoxDecoration loadingDescriptionContainerStyle() {
    return BoxDecoration(
        color: loadingContainer1Color,
        borderRadius: BorderRadius.all(Radius.circular(10)));
  }

  BoxDecoration loadingBgDescriptionContainerStyle() {
    return BoxDecoration(
        color: loadingContainerColor,
        borderRadius: BorderRadius.all(Radius.circular(5)));
  }

  BoxDecoration bgDescriptionContainerStyle() {
    return BoxDecoration(
        color: bgDescriptionContainerColor,
        borderRadius: BorderRadius.all(Radius.circular(5)));
  }

  BoxDecoration roudendBoxImageContainer() {
    return BoxDecoration(
        color: bgErrorColorContainer,
        borderRadius: BorderRadius.all(Radius.circular(20)));
  }

  BoxDecoration immobileBoxStyle() {
    return BoxDecoration(
        color: immobileBoxColor,
        borderRadius: BorderRadius.all(Radius.circular(7)));
  }

  BoxDecoration paymentsBoxStyle() {
    return BoxDecoration(
        color: paymentDetailContainerBgColor,
        border: Border.all(
            color: paymentDetailContainerBorderColor,
            style: BorderStyle.solid,
            width: 1),
        borderRadius: BorderRadius.all(Radius.circular(7)));
  }

  BoxDecoration infoDescriptionContainerStyle() {
    return BoxDecoration(
        border: Border.all(color: immobileBoxColor, width: 2),
        color: bgFormColorContainer,
        borderRadius: BorderRadius.all(Radius.circular(7)));
  }

  BoxDecoration infoDescriptionContainerStyleSuccess() {
    return BoxDecoration(
        border: Border.all(color: baseColor, width: 2),
        color: bgFormColorContainer,
        borderRadius: BorderRadius.all(Radius.circular(7)));
  }
}
