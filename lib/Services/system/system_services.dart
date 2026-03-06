import 'dart:io';
import 'dart:math';

import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SystemServices {
  static String? printerDeviceName;
  Future<void> closeAplicattion({bool? animated}) async {
    await SystemChannels.platform
        .invokeMethod<void>('SystemNavigator.pop', animated);
  }

  Future<File> convertUint8ListTofile(Uint8List image) async {
    final tempDir = await getTemporaryDirectory();
    Random random = Random();
    int randomNumber = random.nextInt(100);
    File file = await File('${tempDir.path}/.png').create();
    file.writeAsBytesSync(image);
    return file;
  }

  Future cleanTemporaryFiles() async {
    Directory dir = await getTemporaryDirectory();
    dir.deleteSync(recursive: true);
    dir.create();
  }

  Future saveNicInPreferences(nic, fullName, phoneNumber) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(PreferencesKeys.userNic, nic);
    prefs.setString(PreferencesKeys.userFullNameMonicipe, fullName);
    prefs.setString(PreferencesKeys.userContactMonicipe, '258${phoneNumber}');
    return true;
  }

  validateCarrierPhoneNumber(phoneNumber) {
    var data = <String, dynamic>{};
    data['is_vodacom'] = false;
    data['is_movitel'] = false;
    data['is_tmcel'] = false;
    if (phoneNumber.substring(0, 5) == '25884' ||
        phoneNumber.substring(0, 5) == '25883') {
      data['is_vodacom'] = true;
    }
    if (phoneNumber.substring(0, 5) == '25886' ||
        phoneNumber.substring(0, 5) == '25887') {
      data['is_movitel'] = true;
    }
    if (phoneNumber.substring(0, 5) == '25882' ||
        phoneNumber.substring(0, 5) == '25882') {
      data['is_tmcel'] = true;
    }
    return data;
  }
}
