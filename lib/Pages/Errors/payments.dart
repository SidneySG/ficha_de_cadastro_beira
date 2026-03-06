import 'dart:convert';
import 'dart:io';

// import 'package:bluetooth_print/bluetooth_print.dart';
// import 'package:bluetooth_print/bluetooth_print_model.dart';
import 'package:chokwe_forms/Models/tax_payments.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentConfirmPage extends StatefulWidget {
  PaymentConfirmPage({super.key, required this.paymentDetails});
  var paymentDetails;
  @override
  State<PaymentConfirmPage> createState() => _PaymentConfirmPageState();
}

class _PaymentConfirmPageState extends State<PaymentConfirmPage> {
  // BluetoothPrint bluetoothPrint = BluetoothPrint.instance;
  bool loadPrinter = false;
  bool _printerSConnected = false;
  // BluetoothDevice? _device;
  String printerStatus = '';
  TaxPaymentsModel? paymentData;
  num paidAmount = 0;
  final formatCurrency = NumberFormat.currency(symbol: "");

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => initBluetooth());
    paymentData = widget.paymentDetails['payment_data'];
    paidAmount = widget.paymentDetails['paid_amount'];
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
        appBar: DefaultAppBar.customBasic(context, StringsConst.noTitle,
            widget.paymentDetails['payment_success'], '/payments_dashboard'),
        backgroundColor: DefaultAppTheme.bgColorPages,
        body: Padding(
          padding: EdgeInsets.all(8.0),
          child: widget.paymentDetails['payment_success']
              // child: true
              ? Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 50,
                      ),
                      Image.asset(
                        'lib/components/assets/icons/done_icon.png',
                        height: 100,
                      ),
                      Text(
                        "Pagamento efectuado com sucesso",
                        style:
                            DefaultAppTheme().descriptionSizedTextStyle(15.0),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      loadPrinter
                          ? Text("Carregando impressora...")
                          : _printerSConnected
                              ? Text("Imprimindo recibo")
                              : Text(
                                  "Nenhum dispositivo conectado, por favor selecione o dispositivo para poder imprimir o recibo",
                                  style: DefaultAppTheme()
                                      .descriptionSizedCustomTextStyle(
                                          14.0, Colors.black),
                                  textAlign: TextAlign.center,
                                ),
                      _printerSConnected
                          ? SizedBox.shrink()
                          : Center(
                              child: SizedBox(
                                width: width * 0.5,
                                child: ElevatedButton.icon(
                                  icon: const SizedBox.shrink(),
                                  style: DefaultAppTheme().buttonFormStyle(
                                      loading: _printerSConnected),
                                  label: Padding(
                                    padding:
                                        EdgeInsets.fromLTRB(20, 10, 20, 10),
                                    child: const Text(
                                      "Actualizar",
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 15),
                                    ),
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      WidgetsBinding.instance
                                          .addPostFrameCallback(
                                              (_) => initBluetooth());
                                      // bluetoothPrint.startScan(
                                      //     timeout: Duration(seconds: 4));
                                    });
                                  },
                                ),
                              ),
                            ),
                      Container(
                        padding: EdgeInsets.only(left: 15, right: 15),
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 10, horizontal: 10),
                                    child: Text(
                                      printerStatus,
                                      style: DefaultAppTheme()
                                          .descriptionSizedCustomTextStyle(
                                              12.0, Colors.black),
                                    ),
                                  ),
                                ],
                              ),
                              Divider(),
                              // StreamBuilder<List<BluetoothDevice>>(
                              //   stream: bluetoothPrint.scanResults,
                              //   initialData: [],
                              //   builder: (c, snapshot) => Column(
                              //     children: snapshot.data!
                              //         .map((d) => ListTile(
                              //               title: Text(
                              //                 d.name ?? '',
                              //                 style: DefaultAppTheme()
                              //                     .descriptionSizedCustomTextStyle(
                              //                         13.0, Colors.black),
                              //               ),
                              //               subtitle: Text(
                              //                 d.address ?? '',
                              //                 style: DefaultAppTheme()
                              //                     .descriptionSizedCustomTextStyle(
                              //                         13.0, Colors.black),
                              //               ),
                              //               onTap: () async {
                              //                 setState(() {
                              //                   _device = d;
                              //                 });
                              //               },
                              //               trailing: _device != null &&
                              //                       _device!.address ==
                              //                           d.address
                              //                   ? Icon(
                              //                       Icons.check,
                              //                       color: Colors.green,
                              //                     )
                              //                   : null,
                              //             ))
                              //         .toList(),
                              //   ),
                              // ),
                              Divider(),
                              Padding(
                                padding: EdgeInsets.fromLTRB(20, 5, 20, 10),
                                child: Column(
                                  children: <Widget>[
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        OutlinedButton(
                                          child: Text('Conectar'),
                                          onPressed: _printerSConnected
                                              ? null
                                              : () async {
                                                  // if (_device != null &&
                                                  //     _device!.address !=
                                                  //         null) {
                                                  //   setState(() {
                                                  //     printerStatus =
                                                  //         'Conectando...';
                                                  //   });
                                                  //   await bluetoothPrint
                                                  //       .connect(_device!);
                                                  // } else {
                                                  //   setState(() {
                                                  //     printerStatus =
                                                  //         'Selecione o dispositivo';
                                                  //   });
                                                  //   print(
                                                  //       'please select device');
                                                  // }
                                                },
                                        ),
                                        SizedBox(width: 10.0),
                                        OutlinedButton(
                                          child: Text('Imprimir'),
                                          onPressed: _printerSConnected
                                              ? () async {
                                                  setState(() {
                                                    printerStatus =
                                                        'Imprimindo...';
                                                  });
                                                  printRecipt();
                                                  // await bluetoothPrint
                                                  //     .disconnect();
                                                }
                                              : null,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                )
              : Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 150,
                      ),
                      Image.asset(
                        'lib/components/assets/icons/erroricon.png',
                        height: 200,
                      ),
                      Text(
                        widget.paymentDetails['message'],
                        style:
                            DefaultAppTheme().descriptionSizedTextStyle(15.0),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
        ));
  }

  initBluetooth() async {
    setState(() {
      loadPrinter = true;
    });
    // bluetoothPrint.startScan(timeout: Duration(seconds: 4));

    // // bool isConnected = await bluetoothPrint.isConnected ?? false;
    // // bluetoothPrint.state.listen((state) {
    // //   print('******************* cur device status: $state');

    // //   switch (state) {
    // //     case BluetoothPrint.CONNECTED:
    // //       setState(() {
    // //         _printerSConnected = true;
    // //         printerStatus = 'connect success';
    // //       });
    // //       break;
    // //     case BluetoothPrint.DISCONNECTED:
    // //       setState(() {
    // //         _printerSConnected = false;
    // //         printerStatus = 'disconnect success';
    // //       });
    // //       break;
    // //     default:
    // //       break;
    // //   }
    // });

    if (!mounted) return;

    // if (isConnected) {
    //   setState(() {
    //     _printerSConnected = true;
    //     printRecipt();
    //   });
    // }
    setState(() {
      loadPrinter = false;
    });
  }

  printRecipt() async {
    print("Start printing..");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var munName = prefs.getString(PreferencesKeys.userMunicipioDescription);
    Map<String, dynamic> config = Map();

    // List<LineText> list = [];

    ByteData data = await rootBundle.load(IconApp.reciptLogo);
    final Uint8List imageBytes = data.buffer.asUint8List();
    // List<int> imageBytes =
    //     data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    print("Start convert image $imageBytes");

    // final bytes = File(IconApp.reciptLogo).readAsBytesSync();
    String base64Image = base64Encode(imageBytes);
    print("Sucess convert image");

    // list.add(LineText(linefeed: 1));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: '$munName',
    //     weight: 1,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // print("Load var success");
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: '--------------------------------',
    //     weight: 1,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // // list.add(LineText(
    // //     type: LineText.TYPE_TEXT,
    // //     content: 'Data:',
    // //     weight: 1,
    // //     align: LineText.ALIGN_CENTER,
    // //     fontZoom: 2,
    // //     linefeed: 1));
    // list.add(LineText(linefeed: 1));

    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: '--------------------------------',
    //     weight: 1,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: '${paymentData!.descricao}',
    //     weight: 1,
    //     align: LineText.ALIGN_CENTER,
    //     fontZoom: 2,
    //     linefeed: 1));
    // list.add(LineText(linefeed: 1));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: 'Total pago',
    //     weight: 1,
    //     align: LineText.ALIGN_LEFT,
    //     x: 0,
    //     relativeX: 0,
    //     linefeed: 0));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: '${paidAmount.toString()} MT',
    //     weight: 1,
    //     align: LineText.ALIGN_LEFT,
    //     x: 350,
    //     relativeX: 0,
    //     linefeed: 0));
    // // list.add(LineText(
    // //     type: LineText.TYPE_TEXT,
    // //     content: '数量',
    // //     weight: 1,
    // //     align: LineText.ALIGN_LEFT,
    // //     x: 500,
    // //     relativeX: 0,
    // //     linefeed: 1));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: '---------------------------------------------',
    //     weight: 1,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: 'Cobrado por Cobrador name',
    //     align: LineText.ALIGN_LEFT,
    //     x: 0,
    //     relativeX: 0,
    //     linefeed: 0));
    // // list.add(LineText(
    // //     type: LineText.TYPE_TEXT,
    // //     content: 'Cobrador name',
    // //     align: LineText.ALIGN_LEFT,
    // //     x: 350,
    // //     relativeX: 0,
    // //     linefeed: 0));
    // // list.add(LineText(
    // //     type: LineText.TYPE_TEXT,
    // //     content: '12.0',
    // //     align: LineText.ALIGN_LEFT,
    // //     x: 500,
    // //     relativeX: 0,
    // //     linefeed: 1));

    // list.add(LineText(
    //     type: LineText.TYPE_TEXT,
    //     content: 'QR Code',
    //     weight: 1,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // list.add(LineText(linefeed: 1));
    // list.add(LineText(
    //     type: LineText.TYPE_IMAGE,
    //     content: base64Image,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // print("Load List recipt success");
    // await bluetoothPrint.printReceipt(config, list);
  }

  printRecipt2() async {
    Map<String, dynamic> config = Map();
    config['width'] = 40; //
    config['height'] = 70; //
    config['gap'] = 2; //

    // x、y坐标位置，单位dpi，1mm=8dpi
    // List<LineText> list = [];
    // list.add(
    //     LineText(type: LineText.TYPE_TEXT, x: 10, y: 10, content: 'A Title'));
    // list.add(LineText(
    //     type: LineText.TYPE_TEXT, x: 10, y: 40, content: 'this is content'));
    // list.add(LineText(
    //     type: LineText.TYPE_QRCODE, x: 10, y: 70, content: 'qrcode i\n'));
    // list.add(LineText(
    //     type: LineText.TYPE_BARCODE, x: 10, y: 190, content: 'qrcode i\n'));

    // List<LineText> list1 = [];
    // ByteData data = await rootBundle.load(IconApp.reciptLogo);
    // List<int> imageBytes =
    //     data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    // String base64Image = base64Encode(imageBytes);
    // list1.add(LineText(
    //   type: LineText.TYPE_IMAGE,
    //   x: 10,
    //   y: 10,
    //   content: base64Image,
    // ));

    // await bluetoothPrint.printLabel(config, list);
    // await bluetoothPrint.printLabel(config, list1);
  }
}
