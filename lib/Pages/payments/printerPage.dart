import 'dart:typed_data';
import 'package:chokwe_forms/Models/tax_payments.dart';
import 'package:chokwe_forms/Pages/payments/printer_selection.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

class ReceiptScreen extends StatefulWidget {
  ReceiptScreen({super.key, required this.paymentDetails});
  var paymentDetails;
  @override
  _ReceiptScreenState createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final BlueThermalPrinter printer = BlueThermalPrinter.instance;
  TaxPaymentsModel? paymentData;
  String title = "Recibo de Pagamento";
  String info = "Cobrado por ";
  String copyText = "Desenhado por e-stm.co.mz";
  String description = "Descricao";
  String fullName = "";
  String nic = "";
  String reciptNumber = "";
  String ref = "";
  String nameMunicipio = "";
  String logo = "";
  String qrCodeUrl = "";
  num totalAmount = 0.00;
  num totalDebit = 0.00;
  DateTime currentDate = DateTime.now();
  Uint8List? qrCodeImage;
  Uint8List? logoImage;
  bool? printConected;
  bool printed = false;

  BluetoothDevice? _selectedPrinter;
  List<BluetoothDevice> _devices = [];

  @override
  void initState() {
    super.initState();
    _generateQRCode();
    _getDevices();
    getInitialData();
    _loadLogo();
  }

  getInitialData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // nic = prefs.getString(PreferencesKeys.userNic)!;
    // fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    print("Start validate the data ${widget.paymentDetails}");
    setState(() {
      paymentData = widget.paymentDetails['payment_data'];
      totalDebit = double.parse(widget.paymentDetails['total_debt']);
      totalAmount = widget.paymentDetails['paid_amount'];
      reciptNumber = widget.paymentDetails['recipt_number'];
      qrCodeUrl = widget.paymentDetails['qr_code_url'];
      ref = widget.paymentDetails['ref'];
      nic = widget.paymentDetails['nic'];
      description = widget.paymentDetails['description'];
      fullName = widget.paymentDetails['municipe_name'];
      nameMunicipio = widget.paymentDetails['nome_municipio'];
      logo = widget.paymentDetails['logo'];
    });
    print("End validate the data ");
  }

  Future<void> _loadLogo() async {
    try {
      // setState(() {
      //   loading =
      // });
      final response = await http.get(Uri.parse(widget.paymentDetails['logo']));
      if (response.statusCode == 200) {
        setState(() {
          logoImage = response.bodyBytes;
          print("The ima is loaded");
        });
      } else {
        print("Erro ao carregar o logo: ${response.statusCode}");
      }
    } catch (e) {
      print("Erro ao carregar o logo: $e");
    }
  }

  Future<void> _generateQRCode() async {
    try {
      final qrPainter = QrPainter(
        data: '${widget.paymentDetails['qr_code_url']}',
        version: QrVersions.auto,
        gapless: false,
        color: Colors.black,
        emptyColor: Colors.white,
      );

      final picData = await qrPainter.toImageData(110); // Tamanho do QR Code
      if (picData != null) {
        setState(() {
          qrCodeImage = picData.buffer.asUint8List();
        });
      }
    } catch (e) {
      print("Erro ao gerar o QR Code: $e");
    }
  }

  // Função para buscar dispositivos emparelhados
  Future<void> _getDevices() async {
    print("Load device ");
    try {
      // List<BluetoothDevice> devices = await printer.getBondedDevices();
      printConected = await printer.isConnected;
      setState(() {
        // _devices = devices;
        printConected = printConected;
      });
    } catch (e) {
      print("Erro ao buscar dispositivos: $e");
    }
  }

  // Função para conectar e imprimir o recibo
  Future<void> _printReceipt() async {
    try {
      // if (_selectedPrinter == null) {
      //   print("Nenhuma impressora selecionada.");
      //   return;
      // }

      // Conecta à impressora selecionada
      printConected = await printer.isConnected;
      if (!printConected!) {
        // await printer.connect(_selectedPrinter!);
          print("Nenhuma impressora selecionada.");
          return;
      }

      await originalRecipt(printer);
      await originalReciptDuplicated(printer);
      setState(() {
        printed = true;
      });
      // redirectToPaymentDashboard();
    } catch (e) {
      print("Erro ao imprimir: $e");
    }
  }

  Future originalRecipt(BlueThermalPrinter printer) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // var munName = prefs.getString(PreferencesKeys.userMunicipioDescription);
    var stmUserNmae = prefs.getString(PreferencesKeys.stmUserName);
    info = 'Cobrado por: $stmUserNmae';
    var date = DateFormat('dd/MM/yyyy HH:mm').format(currentDate);

    // printer.printNewLine();

    if (logoImage != null) {
      printer.printImageBytes(logoImage!);
      // printer.printNewLine();
    }

    // printer.printNewLine();
    printer.printCustom(nameMunicipio, 1, 1);
    printer.printNewLine();
    printer.printCustom('Recibo Nr: $reciptNumber', 0, 1);
    printer.printCustom("-------------------------------", 1, 1);
    printer.printLeftRight("Data:", date, 0);
    printer.printLeftRight("Ref:", ref.toString(), 0);
    printer.printLeftRight("Nic:", nic, 0);
    printer.printLeftRight("Nome:", fullName, 0);
    // printer.printNewLine();
    printer.printCustom("-------------------------------", 1, 1);
    printer.printCustom(description.toString(), 0, 1);
    // printer.printNewLine();
    // printer.printCustom("-------------------------------", 1, 1);
    // printer.printNewLine();

    printer.printLeftRight("Total Pago:", "$totalAmount MT", 0);
    printer.printLeftRight("Remanescente:", "$totalDebit MT", 0);
    printer.printCustom("-------------------------------", 1, 1);
    printer.printCustom(info, 0, 0);
    // printer.printNewLine();

    if (qrCodeImage != null) {
      printer.printImageBytes(qrCodeImage!);
      // printer.printNewLine();
    }

    printer.printCustom(copyText, 0, 1);
    // printer.printNewLine();

    printer.paperCut();
  }

  Future originalReciptDuplicated(BlueThermalPrinter printer) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    // var munName = prefs.getString(PreferencesKeys.userMunicipioDescription);
    var stmUserNmae = prefs.getString(PreferencesKeys.stmUserName);
    info = 'Cobrado por: $stmUserNmae';
    var date = DateFormat('dd/MM/yyyy HH:mm').format(currentDate);

    // printer.printNewLine();

    if (logoImage != null) {
      printer.printImageBytes(logoImage!);
      // printer.printNewLine();
    }

    // printer.printNewLine();
    printer.printCustom(nameMunicipio, 1, 1);
    printer.printNewLine();
    printer.printCustom("Duplicado", 1, 1);
    // printer.printNewLine();
    printer.printCustom('Recibo Nr: $reciptNumber', 0, 1);
    printer.printCustom("-------------------------------", 1, 1);
    printer.printLeftRight("Data:", date, 0);
    printer.printLeftRight("Ref:", ref.toString(), 0);
    printer.printLeftRight("Nic:", nic, 0);
    printer.printLeftRight("Nome:", fullName, 0);
    // printer.printNewLine();
    printer.printCustom("-------------------------------", 1, 1);
    printer.printCustom(description.toString(), 0, 1);
    // printer.printNewLine();
    // printer.printCustom("-------------------------------", 1, 1);
    // printer.printNewLine();

    printer.printLeftRight("Total Pago:", "$totalAmount MT", 0);
    printer.printLeftRight("Remanescente:", "$totalDebit MT", 0);
    printer.printCustom("-------------------------------", 1, 1);
    printer.printCustom(info, 0, 0);
    // printer.printNewLine();

    if (qrCodeImage != null) {
      printer.printImageBytes(qrCodeImage!);
      // printer.printNewLine();
    }

    printer.printCustom(copyText, 1, 1);
    // printer.printNewLine();

    printer.paperCut();
  }

  redirectToPaymentDashboard() {
    Navigator.of(context).pushNamedAndRemoveUntil(
        '/payments_dashboard', (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.customBasic(
          context, StringsConst.noTitle, true, '/payments_dashboard'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Text(title,
              //     style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              // SizedBox(height: 10),
              // Text("Data: ${DateFormat('dd/MM/yyyy').format(currentDate)}"),
              // Text(info, style: TextStyle(fontSize: 16)),
              // SizedBox(height: 10),
              // Text("Total Pago: R\$ $totalAmount",
              //     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              // SizedBox(height: 20),
              // qrCodeImage != null
              //     ? Image.memory(qrCodeImage!, width: 200, height: 200)
              //     : CircularProgressIndicator(), // Mostra QR Code gerado ou indicador de carregamento
              // SizedBox(height: 20),
              Image.asset(
                'lib/components/assets/icons/done_icon.png',
                height: 100,
              ),
              Text(
                "Pagamento efectuado com sucesso",
                style: DefaultAppTheme().descriptionSizedTextStyle(15.0),
                textAlign: TextAlign.center,
              ),
              SizedBox(
                height: 10,
              ),
              // Text(
              //   "Por favor, selecione a impressora",
              //   style: DefaultAppTheme()
              //       .descriptionSizedCustomTextStyle(14.0, Colors.black),
              //   textAlign: TextAlign.center,
              // ),

              Container(
                width: 300,
                padding: EdgeInsets.all(10.0),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(7)),
                    boxShadow: [
                      BoxShadow(
                          color: const Color.fromARGB(255, 197, 197, 197)
                              .withOpacity(0.5),
                          spreadRadius: 1,
                          blurRadius: 15,
                          offset: Offset(0, 3))
                    ],
                    color: Colors.white),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Impressora:", style: DefaultAppTheme().descriptionSizedTextStyleBlack(13.0),),
                    InkWell(
                      
                      onTap: () => {
                          // Navigator.of(context).pushNamed("/printer_selection");
                      Navigator.push(context, MaterialPageRoute(builder: (context) => PrinterSelectionPage()),).then((res) => _getDevices())

                      },
                        child: Text(printConected == true ? "${SystemServices.printerDeviceName}" : "Selecione a impressora", style: DefaultAppTheme().descriptionSizedTextStyle(13.0),)),
                  ],
                ),
              ),
              // Dropdown para selecionar impressora
              // DropdownButton<BluetoothDevice>(
              //   hint: Text('Selecione a Impressora'),
              //   value: _selectedPrinter,
              //   items: _devices.map((device) {
              //     return DropdownMenuItem(
              //       value: device,
              //       child: Text(device.name ?? ''),
              //     );
              //   }).toList(),
              //   onChanged: (device) {
              //     setState(() {
              //       _selectedPrinter = device;
              //     });
              //   },
              // ),

              SizedBox(height: 20),
              printConected == true ? printed ? Text("Impressão finalizada", style: DefaultAppTheme().descriptionSizedTextStyle(18.0),) : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  textStyle: TextStyle(color: Colors.white),
                  backgroundColor: DefaultAppTheme.baseColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7.0),
                  ),
                ),
                onPressed: _printReceipt,
                child: Text('Imprimir Recibo'),
              ) : const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}
