import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrinterSelectionPage extends StatefulWidget {
  const PrinterSelectionPage({super.key});

  @override
  State<PrinterSelectionPage> createState() => _PrinterSelectionPageState();
}

class _PrinterSelectionPageState extends State<PrinterSelectionPage> {
  final BlueThermalPrinter printer = BlueThermalPrinter.instance;
  BlueThermalPrinter bluetooth = BlueThermalPrinter.instance;
  List<BluetoothDevice> devices = [];
  BluetoothDevice? selectedDevice;
  bool isPrinterConected = false;

  bool isLoading = false;
  String deviceName = "";

  @override
  void initState() {
    super.initState();
    _getPairedDevices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DefaultAppBar.customPrinter(context, "Impressora", _getPairedDevices),
      body: isLoading ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            LoadingIndicator.simpleLoading(color: Colors.grey),
            SizedBox(
              height: 10,
            ),
            Text("Procurando Dispositivos", style: DefaultAppTheme().descriptionSizedTextStyle(15.0),)
          ],
        ),
      ) : devices.length > 0 ? Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: devices.length,
              itemBuilder: (context, index) {
                return ListTile(
                  dense: true,
                  focusColor: Colors.grey,
                  title: Text(devices[index].name ?? "Dispositivo sem nome", style: DefaultAppTheme().descriptionSizedTextStyleBlack(13.0),),
                  subtitle: Text(devices[index].address!, style: DefaultAppTheme().descriptionSizedTextStyle(11.0)),
                  onTap: () => _connectToDevice(devices[index]),
                );
              },
            ),
          ),
          isPrinterConected ? Container(
            height: 90,
            padding: EdgeInsets.all(15.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: EdgeInsets.only(left: 10, right: 10, top: 3, bottom: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(7.0),
                        color: Colors.green
                      ),
                      child: Text("Conectado"),
                    ),
                    // InkWell(
                    //   onTap: () => {
                    //     getPrinter()
                    //   },
                    //   child: Container(
                    //     padding: EdgeInsets.only(left: 10, right: 10, top: 3, bottom: 3),
                    //     decoration: BoxDecoration(
                    //         borderRadius: BorderRadius.circular(7.0),
                    //         color: Colors.grey
                    //     ),
                    //     child: Text("Testar"),
                    //   ),
                    // ),
                  ],
                ),
                SizedBox(
                  height: 8.0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Nome: "),
                    Text(deviceName)
                  ],
                ),
              ],
            ),
          ) : SizedBox.shrink()
        ],
      ) : Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                IconApp
                    .noPrinter,
                height: 50,
              ),
              SizedBox(
                height: 10,
              ),
              Text("Nenhum Dispositivos encontrado", style:  DefaultAppTheme().descriptionSizedTextStyle(15.0))
            ],
        ),
      ),
    );
  }

  getPrinter() async {
    await originalRecipt();
  }
  Future originalRecipt() async {
    bool? printConected = await printer.isConnected;
    if (!printConected!) {
      // await printer.connect(_selectedPrinter!);
      print("Nenhuma impressora selecionada.");
      return;
    }

    print("Start print ");
    printer.printCustom("Teste", 1, 1);
    printer.printNewLine();
    printer.printLeftRight("Data:", "d57", 0);
    printer.printNewLine();
    printer.printCustom("Teste", 0, 1);



    printer.paperCut();
    print("Start print 1");
  }

  void _getPairedDevices() async {
    setState(() {
      isLoading = true;
    });
    try {
      final pairedDevices = await bluetooth.getBondedDevices();
      setState(() {
        devices = pairedDevices;
        isLoading = false;
      });
    } catch (e) {
      print("Erro ao buscar dispositivos: $e");
    }

  }

  void _connectToDevice(BluetoothDevice device) async {
    try {
      await bluetooth.connect(device);
      setState(() {
        selectedDevice = device;

      });
      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(content: Text("Conectado a ${device.name}")),
      // );
      setState(() {
        SystemServices.printerDeviceName = device.name;
        deviceName = device.name ?? "Dispositivo sem nome";
        isPrinterConected = true;
      });
    } catch (e) {
      print("Erro ao conectar: $e");
    }
  }
}
