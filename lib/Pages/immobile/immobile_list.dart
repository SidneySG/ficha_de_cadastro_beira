import 'dart:convert';

import 'package:chokwe_forms/Models/immobile_model.dart';
import 'package:chokwe_forms/Pages/forms/matriz_predial/form_edit.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/immobile_card.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImmobileListPage extends StatefulWidget {
  const ImmobileListPage({super.key});

  @override
  State<ImmobileListPage> createState() => _ImmobileListPageState();
}

class _ImmobileListPageState extends State<ImmobileListPage> {
  List<ImmobileModel> immobileList = [];
  int totalImmobile = 0;
  bool loading = false;

  String fullName = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // getImmobile();
    getUpdatedImobileList();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.immobile),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Padding(
        padding: EdgeInsets.only(top: 20, left: 10, right: 10),
        child: Container(
          padding: EdgeInsets.all(7),
          height: height * 0.8,
          width: width * 1,
          decoration: DefaultAppTheme().formContainerStyle(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "$fullName - ",
                          style: DefaultAppTheme().formTitleTextStyle(),
                        ),
                        Text(
                          totalImmobile > 1
                              ? "${totalImmobile} Imóveis registrados."
                              : "${totalImmobile} Imóvel registrado.",
                          style:
                              DefaultAppTheme().descriptionSizedTextStyle(12.0),
                        ),
                      ],
                    ),
                    // InkWell(
                    //   onTap: () {
                    //     InfoPopupWidget(
                    //       contentTitle: 'Info Popup Details',
                    //       child: Icon(
                    //         Icons.info,
                    //         color: Colors.pink,
                    //       ),
                    //     );
                    //   },
                    //   child: Icon(
                    //     Ionicons.information_circle,
                    //     color: DefaultAppTheme.iconFieldIconColor,
                    //   ),
                    // )
                    InfoPopupWidget(
                      contentTitle: StringsConst.immobileListDesc,
                      contentTheme: InfoPopupContentTheme(
                        infoContainerBackgroundColor:
                            DefaultAppTheme.bgColorPages,
                        infoTextStyle:
                            DefaultAppTheme().descriptionSizedTextStyle(12.0),
                        contentPadding: const EdgeInsets.all(8),
                        contentBorderRadius:
                            BorderRadius.all(Radius.circular(7)),
                        infoTextAlign: TextAlign.center,
                      ),
                      dismissTriggerBehavior:
                          PopupDismissTriggerBehavior.onTapArea,
                      // areaBackgroundColor: const Color.fromARGB(20, 255, 193, 7),
                      indicatorOffset: Offset.zero,
                      contentOffset: Offset.zero,
                      child: Icon(
                        Ionicons.information_circle,
                        color: DefaultAppTheme.iconFieldIconColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: height * 0.02,
                ),
                GestureDetector(
                  onTap: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    var nic = prefs.setString(PreferencesKeys.userNic,
                        immobileList[0].contribuente!.toString());
                    print('CONTRIBUINTE $nic');
                    Navigator.of(context).pushNamed('/matriz_predial_form_2');
                  },
                  child:
                      CustomCard().newRecordCard(height, 'Novo Registro', ''),
                ),
                loading
                    ? Center(
                        child: LoadingIndicator.simpleLoading(
                            color: DefaultAppTheme.iconFieldIconColor),
                      )
                    : Container(
                        padding: EdgeInsets.only(bottom: 5),
                        height: height * 0.75,
                        child: ListView.builder(
                            scrollDirection: Axis.vertical,
                            shrinkWrap: true,
                            itemCount:
                                immobileList == [] ? 1 : immobileList.length,
                            itemBuilder: (BuildContext context, int index) {
                              return GestureDetector(
                                onTap: () {
                                  print("Toched in IMMOBILE");
                                  ImmobileModel immibile = immobileList[index];

                                  // Navigator.of(context).pushNamed(
                                  //     '/bancas_fixas_form',
                                  //     arguments: immobileList[index]);
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => EditMatrizPredialPage(
                                                immobile: immibile,
                                              )));
                                },
                                child: CustomCard().immobileCard(
                                    height,
                                    immobileList[index].imBairro,
                                    getImmobileDate(immobileList[index])),
                              );
                            }),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  getImmobile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var immobile = prefs.getString(PreferencesKeys.userImoveis);
    var jsonData = jsonDecode(immobile!);
    print("Meus imoveis: $jsonData");
    setState(() {
      jsonData
          .forEach((item) => immobileList.add(ImmobileModel.fromJson(item)));
    });
    // ImmobileModel
  }

  getImmobileDate(ImmobileModel immobile) {
    print(
        "Validano data de construcap ${immobile.dataConstrucao} ${immobile.dataConstrucao!.contains('/')}");
    if (immobile.dataConstrucao!.isNotEmpty &&
        immobile.dataConstrucao!.contains('/') == false) {
      if (immobile.dataConstrucao!.length == 4) {
        return immobile.dataConstrucao!.toString();
      } else {
        var immobileDate =
            DateFormat("yyyy-MM-dd").parse(immobile.dataConstrucao!);

        return DateFormat('yyyy').format(immobileDate).toString();
      }
    } else {
      return '-- -- --';
    }
  }

  getUpdatedImobileList() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var phoneContact = prefs.getString(PreferencesKeys.userContactMonicipe);
    fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    var resp = await NicRequests().getImmobileList(phoneContact);
    var jsonresp = jsonDecode(resp);
    setState(() {
      totalImmobile = jsonresp['total_immobile'];
      print("My imobiles ${jsonresp['immobile']}");
      jsonresp['immobile']
          .forEach((item) => immobileList.add(ImmobileModel.fromJson(item)));
      loading = false;
    });
  }
}
