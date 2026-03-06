import 'dart:convert';
import 'dart:typed_data';

// import 'package:bluetooth_print/bluetooth_print.dart';
// import 'package:bluetooth_print/bluetooth_print_model.dart';
import 'package:chokwe_forms/Models/tax_payments.dart';
import 'package:chokwe_forms/Pages/Authentication/payments_validations.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentDashboardPage extends StatefulWidget {
  const PaymentDashboardPage({super.key});

  @override
  State<PaymentDashboardPage> createState() => _PaymentDashboardPageState();
}

class _PaymentDashboardPageState extends State<PaymentDashboardPage>
    with TickerProviderStateMixin {
  AnimationController? _animationController;
  ScrollController _scrollController = ScrollController();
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
    _animationController = BottomSheet.createAnimationController(this);
    _animationController!.duration = Duration(milliseconds: 500);
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basicProfile(
          context, "Faturação", Ionicons.home, '/dashboard_inside'),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(5.0),
                decoration: BoxDecoration(
                    color: DefaultAppTheme.loadingContainerColor,
                    border: Border(
                        top: BorderSide(
                      color: DefaultAppTheme.baseColor,
                      width: 6.0,
                    ))),
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text(
                    StringsConst.taxPaymentDescription,
                    style: DefaultAppTheme().descriptionSizedCustomTextStyle(
                        12.0, Color.fromARGB(255, 119, 119, 119)),
                  ),
                ),
              ),
              SizedBox(
                height: 5,
              ),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: GestureDetector(
                        onTap: () {
                          print("Show number validation");
                          showNumberValidateArea();
                        },
                        child: Container(
                          padding: EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                              color: DefaultAppTheme.baseColor,
                              borderRadius:
                                  BorderRadius.all(Radius.circular(5.0)),
                              border: Border.all(
                                  color: DefaultAppTheme.baseColor,
                                  style: BorderStyle.solid,
                                  width: 2)),
                          child: Center(
                            child: Text(
                              "Pagamentos de taxas",
                              style: DefaultAppTheme()
                                  .descriptionSizedTextWhiteStyle(13.0),
                            ),
                          ),
                        ),
                        // child: DottedBorder(
                        //   color: DefaultAppTheme.baseColor,
                        //   dashPattern: [10, 4],
                        //   strokeWidth: 2,
                        //   padding: EdgeInsets.all(8),
                        //   borderPadding: EdgeInsets.all(4),
                        //   child: Container(
                        //     padding: EdgeInsets.all(4.0),
                        //     child: Text(
                        //       "Pagamentos de taxas",
                        //       style: DefaultAppTheme()
                        //           .descriptionSizedTextStyleBlack(13.0),
                        //     ),
                        //   ),
                        // ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 5,
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Container(
                      width: 50,
                      decoration: BoxDecoration(
                          color: DefaultAppTheme.iconFieldIconColor),
                      padding: EdgeInsets.all(7.0),
                      child: Icon(
                        Ionicons.information,
                        color: DefaultAppTheme.titleTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              // ClipRRect(
              //   borderRadius: BorderRadius.circular(5),
              //   child: GestureDetector(
              //     onTap: () {
              //       print("Show number validation");
              //       Navigator.of(context).pushNamed('/printer_test');
              //     },
              //     child: Container(
              //       padding: EdgeInsets.all(8.0),
              //       decoration: BoxDecoration(
              //           borderRadius: BorderRadius.all(Radius.circular(5.0)),
              //           border: Border.all(
              //               color: DefaultAppTheme.baseColor,
              //               style: BorderStyle.solid,
              //               width: 2)),
              //       child: Text(
              //         "Teste da Impresora",
              //         style: DefaultAppTheme()
              //             .descriptionSizedTextStyleBlack(13.0),
              //       ),
              //     ),
              //     // child: DottedBorder(
              //     //   color: DefaultAppTheme.baseColor,
              //     //   dashPattern: [10, 4],
              //     //   strokeWidth: 2,
              //     //   padding: EdgeInsets.all(8),
              //     //   borderPadding: EdgeInsets.all(4),
              //     //   child: Container(
              //     //     padding: EdgeInsets.all(4.0),
              //     //     child: Text(
              //     //       "Pagamentos de taxas",
              //     //       style: DefaultAppTheme()
              //     //           .descriptionSizedTextStyleBlack(13.0),
              //     //     ),
              //     //   ),
              //     // ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  showNumberValidateArea() {
    return showModalBottomSheet<dynamic>(
        useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.5),
        isScrollControlled: true,
        context: context,
        transitionAnimationController: _animationController,
        builder: (BuildContext bc) {
          return ConstrainedBox(
            constraints:
                BoxConstraints(maxHeight: MediaQuery.of(context).size.height),
            child: const PaymentsValidationsPage(),
          );
        });
  }

  printRecipt() async {
    print("Start printing..");
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var munName = prefs.getString(PreferencesKeys.userMunicipioDescription);
    Map<String, dynamic> config = Map();

    // List<LineText> list = [];
    var qrcode = QrImageView(
      data: 'This is a simple QR code',
      version: QrVersions.auto,
      size: 50,
      gapless: false,
    );
    ByteData? qrBytes = await QrPainter(
      data: "http://www.google.com",
      // topLeftRadius: 10,
      // bottomLeftRadius: 10,
      // topRightRadius: 10,
      // bottomRightRadius: 10,
      gapless: true,
      version: QrVersions.auto,
      color: Colors.black,
      emptyColor: Colors.white,
    ).toImageData(878);
    print("The qrcode $qrBytes");
    ByteData data = await rootBundle.load(IconApp.moneyIcon);
    final Uint8List imageBytes = data.buffer.asUint8List();
    final Uint8List qrImageBytes = qrBytes!.buffer.asUint8List();
    // List<int> imageBytes =
    //     data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    print("Start convert image $imageBytes");

    // final bytes = File(IconApp.reciptLogo).readAsBytesSync();
    String base64Image = base64Encode(imageBytes);
    String base64ImageQr = base64Encode(qrImageBytes);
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
    //     content: 'Descricao',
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
    //     content: '150 MT',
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
    // // list.add(LineText(
    // //     type: LineText.TYPE_IMAGE,
    // //     content: base64Image,
    // //     weight: 5,
    // //     height: 5,
    // //     align: LineText.ALIGN_CENTER,
    // //     linefeed: 1));
    // // list.add(LineText(
    // //   type: LineText.TYPE_IMAGE,
    // //   x: 10,
    // //   y: 10,
    // //   content: base64Image,
    // // ));
    // list.add(LineText(
    //     type: LineText.TYPE_IMAGE,
    //     content: base64ImageQr,
    //     align: LineText.ALIGN_CENTER,
    //     linefeed: 1));
    // List<LineText> list1 = [];
    // list1.add(LineText(
    //   type: LineText.TYPE_IMAGE,
    //   x: 10,
    //   y: 10,
    //   content: base64ImageQr,
    // ));
    // print("Load List recipt success");
    // print("Load List recipt success $list1");
    // await bluetoothPrint.printReceipt(config, list);
    // await bluetoothPrint.printReceipt(config, list1);
  }

  initBluetooth() async {
    setState(() {
      loadPrinter = true;
    });
    // bluetoothPrint.startScan(timeout: Duration(seconds: 4));

    // bool isConnected = await bluetoothPrint.isConnected ?? false;
    // bluetoothPrint.state.listen((state) {
    //   print('******************* cur device status: $state');

    //   switch (state) {
    //     case BluetoothPrint.CONNECTED:
    //       setState(() {
    //         _printerSConnected = true;
    //         printerStatus = 'connect success';
    //       });
    //       break;
    //     case BluetoothPrint.DISCONNECTED:
    //       setState(() {
    //         _printerSConnected = false;
    //         printerStatus = 'disconnect success';
    //       });
    //       break;
    //     default:
    //       break;
    //   }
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
}
