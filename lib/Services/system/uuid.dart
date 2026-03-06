import 'dart:ffi';

import 'package:uuid/data.dart';
import 'package:uuid/uuid.dart';

class UUIDService {
  String formID(int formVersion) {
    var uuid = Uuid();
    var fomr_id = uuid.v1(
        config: V1Options(0x1234, DateTime.now().millisecondsSinceEpoch,
            formVersion, [0x01, 0x23, 0x45, 0x67, 0x89, 0xab], null));

    return fomr_id;
  }
}
