import 'dart:convert';

import 'package:chokwe_forms/Models/fixed_store_model.dart';
import 'package:chokwe_forms/Models/immobile_model.dart';
import 'package:chokwe_forms/Pages/forms/fixed_store/edit.dart';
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

class FixedStoreListPage extends StatefulWidget {
  const FixedStoreListPage({super.key});

  @override
  State<FixedStoreListPage> createState() => _FixedStoreListPageState();
}

class _FixedStoreListPageState extends State<FixedStoreListPage> {
  List<FixedStoreModel> fixedStore = [];
  int totalFixedStore = 0;
  bool loading = false;

  String fullName = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // getImmobile();
    getUpdatedFixedStoreList();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.fixedStoreList),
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
                          totalFixedStore > 1
                              ? "${totalFixedStore} Estabelecimentos registrados."
                              : "${totalFixedStore} Estabelecimento registrado.",
                          style:
                              DefaultAppTheme().descriptionSizedTextStyle(12.0),
                        ),
                      ],
                    ),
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
                    // SharedPreferences prefs =
                    //     await SharedPreferences.getInstance();
                    // print("Nic ${fixedStore[0].contribuente}");
                    // var nic = prefs.setString(PreferencesKeys.userNic,
                    //     fixedStore[0].contribuente!.toString());
                    Navigator.of(context).pushNamed('/bancas_fixas_form');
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
                            itemCount: fixedStore == [] ? 1 : fixedStore.length,
                            itemBuilder: (BuildContext context, int index) {
                              return GestureDetector(
                                  onTap: () {
                                    print("Toched in IMMOBILE");
                                    FixedStoreModel store = fixedStore[index];

                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) => BancaFixaEditForm(
                                                  fixedStore: store,
                                                )));
                                  },
                                  child: CustomCard().fixedStoreCard(
                                    height,
                                    fixedStore[index].mercado.toString(),
                                    // getImmobileDate(fixedStore[index])),
                                    fixedStore[index].endereco.toString(),
                                  ));
                            }),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  getImmobileDate(ImmobileModel immobile) {
    print("Validano data de construcap ${immobile.dataConstrucao.runtimeType}");
    if (immobile.dataConstrucao!.isNotEmpty) {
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

  getUpdatedFixedStoreList() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var phoneContact = prefs.getString(PreferencesKeys.userContactMonicipe);
    fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    var resp = await NicRequests().getFixedStoreList(
      phoneContact,
    );
    var jsonresp = jsonDecode(resp);
    setState(() {
      totalFixedStore = jsonresp['total_fixed_store'];
      print("Banca fixa ${jsonresp['fixed_store']}");
      jsonresp['fixed_store']
          .forEach((item) => fixedStore.add(FixedStoreModel.fromJson(item)));
      loading = false;
    });
  }
}
