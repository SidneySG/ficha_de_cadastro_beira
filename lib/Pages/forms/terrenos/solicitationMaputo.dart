import 'dart:convert';

import 'package:chokwe_forms/Models/landSolicitation.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/nic.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/immobile_card.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:flutter/material.dart';
import 'package:info_popup/info_popup.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SolicitationTerrenoMaputoPage extends StatefulWidget {
  const SolicitationTerrenoMaputoPage({super.key});

  @override
  State<SolicitationTerrenoMaputoPage> createState() =>
      _SolicitationTerrenoMaputoPageState();
}

class _SolicitationTerrenoMaputoPageState
    extends State<SolicitationTerrenoMaputoPage> {
  List<LandSolicitationModel> landSolicitationList = [];
  String fullName = '';
  bool loading = false;
  bool verifyDocStatusLoading = false;
  bool verifySolicitationNotFound = false;
  bool solicitationPaid = false;
  int controlVerifyRequest = 0;
  bool showForm = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getLandSolicitations();
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.terrenoSolicitation),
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
                          landSolicitationList.length > 1
                              ? "${landSolicitationList.length} Pedidos."
                              : "${landSolicitationList.length} Pedido.",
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
                // GestureDetector(
                //   child: CustomCard().landSolicitations(
                //     height,
                //     'Teste formulario',
                //     // getImmobileDate(fixedStore[index])),
                //     '1.0.2',
                //   ),
                //   onTap: () {
                //     Navigator.of(context)
                //         .pushNamed('/terreno_form_maputo', arguments: '2');
                //   },
                // ),
                loading
                    ? Center(
                        child: LoadingIndicator.simpleLoading(
                            color: DefaultAppTheme.iconFieldIconColor),
                      )
                    : landSolicitationList.isEmpty
                        ? Center(
                            child: Text(
                              "Nenhum pedido encontrado",
                              style: DefaultAppTheme()
                                  .descriptionSizedTextStyle(15.0),
                            ),
                          )
                        : Container(
                            padding: EdgeInsets.only(bottom: 5),
                            height: height * 0.75,
                            child: ListView.builder(
                                scrollDirection: Axis.vertical,
                                shrinkWrap: true,
                                itemCount: landSolicitationList.length,
                                itemBuilder: (BuildContext context, int index) {
                                  return GestureDetector(
                                      onTap: () {
                                        print("Toched in IMMOBILE");
                                        setState(() {
                                          controlVerifyRequest = 0;
                                        });

                                        showDialog<void>(
                                            context: context,
                                            barrierDismissible:
                                                false, // user must tap button!
                                            builder:
                                                (BuildContext context) =>
                                                    StatefulBuilder(builder:
                                                        (context, setState) {
                                                      print(
                                                          "Verify control the request $controlVerifyRequest");
                                                      if (controlVerifyRequest ==
                                                          0) {
                                                        print(
                                                            "Getting the request $controlVerifyRequest");
                                                        verifyDocStatus(
                                                            landSolicitationList[
                                                                    index]
                                                                .id
                                                                .toString(),
                                                            setState);
                                                      }
                                                      return AlertDialog(
                                                        title: Center(
                                                          child: Text(
                                                            'Verificando o estado do pedido - ${landSolicitationList[index].numeroPedido.toString()}',
                                                            style: DefaultAppTheme()
                                                                .descriptionSizedTextStyleBlack(
                                                                    17.0),
                                                            textAlign: TextAlign
                                                                .center,
                                                          ),
                                                        ),
                                                        content:
                                                            verifyDocStatusLoading
                                                                ? SizedBox(
                                                                    height: 50,
                                                                    child:
                                                                        Center(
                                                                      child: LoadingIndicator.simpleLoading(
                                                                          color:
                                                                              DefaultAppTheme.iconFieldIconColor),
                                                                    ),
                                                                  )
                                                                : SingleChildScrollView(
                                                                    child: verifySolicitationNotFound
                                                                        ? Center(
                                                                            child: Text('O Pedido não foi encontrado.',
                                                                                style: DefaultAppTheme().descriptionSizedTextStyleBlack(13.0),
                                                                                textAlign: TextAlign.center),
                                                                          )
                                                                        : Center(
                                                                            child:
                                                                                ListBody(
                                                                              children: <Widget>[
                                                                                Text(
                                                                                  solicitationPaid ? 'Pagamento efetuado.' : "Pagamento pendente.",
                                                                                  style: DefaultAppTheme().descriptionSizedTextStyleBlack(13.0),
                                                                                  textAlign: TextAlign.center,
                                                                                ),
                                                                                solicitationPaid ? const SizedBox.shrink() : Text('O pagamento deste pedido ainda não foi efetuado.', style: DefaultAppTheme().descriptionSizedTextStyleBlack(13.0), textAlign: TextAlign.center),
                                                                              ],
                                                                            ),
                                                                          ),
                                                                  ),
                                                        actions: <Widget>[
                                                          verifyDocStatusLoading
                                                              ? const SizedBox
                                                                  .shrink()
                                                              : TextButton(
                                                                  child: Text(
                                                                    showForm
                                                                        ? "Formulário"
                                                                        : "Fechar",
                                                                    style: DefaultAppTheme()
                                                                        .sucessDescriptionSizedTextStyle(
                                                                            15.0),
                                                                  ),
                                                                  onPressed:
                                                                      () {
                                                                    if (showForm) {
                                                                      print(
                                                                          "Redirect");
                                                                      // Navigator.of(context).pushNamed(
                                                                      //     '/terreno_form_maputo',
                                                                      //     arguments: landSolicitationList[index]
                                                                      //         .id
                                                                      //         .toString());
                                                                      Navigator.of(context).pushNamed('/land_inspection_form_beira', arguments: landSolicitationList[index].id.toString());
                                                                    } else {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pop();
                                                                    }
                                                                  },
                                                                ),
                                                        ],
                                                      );
                                                    }));
                                      },
                                      child: CustomCard().landSolicitations(
                                        height,
                                        landSolicitationList[index]
                                            .numeroPedido
                                            .toString(),
                                        // getImmobileDate(fixedStore[index])),
                                        landSolicitationList[index]
                                            .bairro
                                            .toString(),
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

  getLandSolicitations() async {
    setState(() {
      loading = true;
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();
    var userNic = prefs.getString(PreferencesKeys.userNic);
    var agente = prefs.getString(PreferencesKeys.stmUserId);
    print("Server $agente");
    fullName = prefs.getString(PreferencesKeys.userFullNameMonicipe)!;
    var resp = await NicRequests().getLandSolicitations(
      userNic,
      agente,
    );
    var jsonresp = jsonDecode(resp);
    setState(() {
      print("Banca fixa ${jsonresp}");
      jsonresp.forEach((item) =>
          landSolicitationList.add(LandSolicitationModel.fromJson(item)));
      loading = false;
    });
  }

  verifyDocStatus(solicitationID, setState) async {
    setState(() {
      controlVerifyRequest = controlVerifyRequest + 1;
      verifyDocStatusLoading = true;
      verifySolicitationNotFound = false;
    });
    var resp = await NicRequests().verifyLandSolicitations(
      solicitationID,
    );
    var jsonresp = jsonDecode(resp);
    setState(() {
      if (jsonresp is List) {
        verifySolicitationNotFound = true;
        verifyDocStatusLoading = false;
      } else {
        if (jsonresp['data']['status'] != "0") {
          print("Have paid");
          solicitationPaid = true;
          showForm = true;
        }
        verifyDocStatusLoading = false;
      }
    });
  }
}
