import 'dart:async';
import 'dart:convert';
import 'dart:io';

// import 'package:camera/camera.dart';
import 'package:chokwe_forms/Models/bairroModel.dart';
import 'package:chokwe_forms/Models/finalidade.dart';
import 'package:chokwe_forms/Models/loactions.dart';
import 'package:chokwe_forms/Models/municipioModel.dart';
import 'package:chokwe_forms/Models/provinceModel.dart';
import 'package:chokwe_forms/Pages/forms/terrenos/exemple.dart';
import 'package:chokwe_forms/Services/constants/base_const.dart';
import 'package:chokwe_forms/Services/constants/status.dart';
import 'package:chokwe_forms/Services/location/conf.dart';
import 'package:chokwe_forms/Services/location/location_service.dart';
import 'package:chokwe_forms/Services/preferences/keys.dart';
import 'package:chokwe_forms/Services/requests/generic.dart';
import 'package:chokwe_forms/Services/system/system_services.dart';
import 'package:chokwe_forms/Services/system/uuid.dart';
import 'package:chokwe_forms/components/AlertDialog/custom.dart';
import 'package:chokwe_forms/components/appBar/default_app_bar.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/custom_input.dart';
import 'package:chokwe_forms/components/widget/dropDown/expanded_section.dart';
import 'package:chokwe_forms/components/widget/dropDown/scroll_bar.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
import 'package:chokwe_forms/components/widget/snackBar/basic_snack.dart';
import 'package:chokwe_forms/components/widget/snackBar/map_mapping_area.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ionicons/ionicons.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TerrenosForm extends StatefulWidget {
  TerrenosForm({super.key, required this.solicitationId});
  String solicitationId;

  @override
  State<TerrenosForm> createState() => _TerrenosFormState();
}

int _count = 1;

class _TerrenosFormState extends State<TerrenosForm>
    with TickerProviderStateMixin {
  String municipioTypeControllerText = 'Selecione o município';
  String provinciTextControl = 'Selecione a província';
  String bairroTextControl = 'Selecione o bairro';
  String purposeRopertyControllerText = 'Selecione Finalidade';
  String accessControllerText = 'Selecione o acesso';
  String accessControllerTextValue = '';
  String purposeRopertyControllerTextValue = '';
  String groupValueMunCode = '';
  String groupValueProvinceCode = '';
  TextEditingController bairroController = TextEditingController();
  TextEditingController activityValueTypeControler = TextEditingController();
  TextEditingController confortNortControler = TextEditingController();
  TextEditingController confortSulControler = TextEditingController();
  TextEditingController confortEsteControler = TextEditingController();
  TextEditingController confortOestControler = TextEditingController();
  TextEditingController strDateControlerText = TextEditingController();

  bool provinceLoading = false;

  int? groupValue;
  int? groupValue1;
  int? groupValue2;
  int? groupValue3;
  int? groupValue4;
  double animatedHeight = 0;
  double animatedHeightForm = 0.8;

  bool isStrechedDropDown = false;
  bool isStrechedDropDown1 = false;
  bool isStrechedDropDown2 = false;
  bool isStrechedDropDown3 = false;
  bool isStrechedDropDown4 = false;
  bool isStrechedDropDown5 = false;
  bool savedSuccess = false;
  bool savedError = false;
  bool loading = false;
  bool confimationPage = false;
  bool loadMapData = false;
  bool loadMapDataBuilding = false;
  bool assetsLoading = false;
  bool bairroLoading = false;
  bool muniLoading = false;
  bool loadLoacationControl = false;

  List<FinalidadeModel> finalidadeList = [];
  List<String> accessList = [
    "Via de acesso público",
    "Pela parcela do vizinho"
  ];
  List<MunicipioModel> municipioModel = [];
  List<BairroModel> bairroModel = [];
  List<ProvinceModel> provinceList = [];
  List<LocationModel> locations = [];

  List<Map<String, dynamic>> loactionTest = [];
  List<List<dynamic>> loactionTestList = [];
  List<List<dynamic>> loactionTestListLandCalcArea = [];
  List<List<dynamic>> loactionTestListBuildCalcArea = [];

  List<List<dynamic>> loactionTestListBuilding = [];
  List<LatLng> lstLandlocation = [];
  List<LatLng> lstLandlocationBuilding = [];
  List<LatLng> testLandlocation = [
    LatLng(23.766315, 90.425778),
    LatLng(23.764691, 90.424767),
  ];
  List<LatLng> testLandlocationBuilding = [
    LatLng(23.766315, 90.425778),
    LatLng(23.764691, 90.424767),
  ];

  final formKey = GlobalKey<FormState>();
  late ImagePicker _picker;
  // List<CameraDescription>? cameras;
  AnimationController? _animationController;
  XFile? image;
  bool isImage = false;
  List<Marker> markers = [];
  List<Marker> markers1 = [];
  List<Marker> markersBuilding = [];
  List<Map<String, dynamic>> trackLocationWidgetList = [
    {
      "is_loading": false,
      "loaded": false,
      "disabled": false,
    },
  ];
  List<Widget> getValueType = <Widget>[
    Text('Calculado'),
    Text('Estipulado'),
  ];
  bool currentLocationLoading = false;
  bool isNotWasteland = false;
  int markerId = 1;
  int markerIdBuilding = 1;
  double locationLat = 0;
  double locationLog = 0;
  LatLng intialLocation = const LatLng(22.3039, 70.8022);
  final List<bool> _selectedTypeStipulatedValue = <bool>[true, false];
  final Completer<GoogleMapController> _controller = Completer();
  final Completer<GoogleMapController> _controllerBuilding = Completer();
  bool isCalculatedTypeStipulatedValue = false;
  String stringTypeStipulatedID = '0';
  String stringTypeStipulatedValue = 'Calculado';
  bool vertical = false;
  bool takeMapPicture = false;

  File? imageSatelite;

  @override
  void initState() {
    // TODO: implement initState
    _picker = ImagePicker();
    getProvinceAssets();
    getAssets();
    trackLocation();
    _animationController = BottomSheet.createAnimationController(this);
    _animationController!.duration = Duration(milliseconds: 500);
    super.initState();
  }

  String _character = 'Sim';

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: DefaultAppBar.basic(context, StringsConst.groundTitle),
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(top: 35, left: 10, right: 10),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(7),
                height: height * 0.70,
                width: width * 1,
                decoration: DefaultAppTheme().formContainerStyle(),
                child: SingleChildScrollView(
                  child: savedError
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: height * 0.15,
                            ),
                            Image.asset(
                              'lib/components/assets/icons/erroricon.png',
                              height: 200,
                            ),
                            Text(
                              "Não foi possível submeter os seus dados, tente novamente.",
                              style: DefaultAppTheme()
                                  .descriptionSizedTextStyle(15.0),
                              textAlign: TextAlign.center,
                            )
                          ],
                        )
                      : savedSuccess
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SizedBox(
                                  height: height * 0.15,
                                ),
                                Image.asset(
                                  'lib/components/assets/icons/done_icon.png',
                                  height: 200,
                                ),
                                Text(
                                  "Formulário submetido com sucesso",
                                  style: DefaultAppTheme()
                                      .descriptionSizedTextStyle(15.0),
                                  textAlign: TextAlign.center,
                                )
                              ],
                            )
                          : confimationPage
                              ? AnimatedOpacity(
                                  opacity: confimationPage ? 1.0 : 0.0,
                                  duration: const Duration(seconds: 1),
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                        left: 10, right: 10, top: 10),
                                    child: Column(
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text("Confirme os dados",
                                                style: DefaultAppTheme()
                                                    .formInputTextSizedStyle(
                                                        18.0)),
                                            SizedBox(
                                              width: width * 0.03,
                                            ),
                                            InkWell(
                                              onTap: () {
                                                loading
                                                    ? const SizedBox()
                                                    : setState(() {
                                                        animatedHeight = 0;
                                                        animatedHeightForm =
                                                            0.8;
                                                        confimationPage = false;
                                                        loadMapData = false;
                                                      });
                                              },
                                              child: Image.asset(
                                                IconApp.editIcon,
                                                height: 20,
                                              ),
                                            )
                                          ],
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Província:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(provinciTextControl,
                                        //         style: DefaultAppTheme()
                                        //             .titleTextStyle()),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Município:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(
                                        //       municipioTypeControllerText,
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Bairro:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(
                                        //       bairroTextControl,
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Finalidade:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(
                                        //       purposeRopertyControllerText,
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //   ],
                                        // ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Área do Talhão:",
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                            Text(
                                              caluleAreaFromTerrenoPoligon()
                                                  .toStringAsFixed(2),
                                              style: DefaultAppTheme()
                                                  .titleTextStyle(),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        isNotWasteland
                                            ? Column(
                                                children: [
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        "Área Construída:",
                                                        style: DefaultAppTheme()
                                                            .titleTextStyle(),
                                                      ),
                                                      Text(
                                                        caluleAreaFromBuildingPoligon()
                                                            .toStringAsFixed(2),
                                                        style: DefaultAppTheme()
                                                            .titleTextStyle(),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: height * 0.02,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        "Data de Atribuição de Talhões:",
                                                        style: DefaultAppTheme()
                                                            .titleTextStyle(),
                                                      ),
                                                      Text(
                                                        strDateControlerText
                                                            .text,
                                                        style: DefaultAppTheme()
                                                            .titleTextStyle(),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: height * 0.02,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        "Tipo de valor de actividade",
                                                        style: DefaultAppTheme()
                                                            .titleTextStyle(),
                                                      ),
                                                      Text(
                                                        stringTypeStipulatedValue,
                                                        style: DefaultAppTheme()
                                                            .titleTextStyle(),
                                                      ),
                                                    ],
                                                  ),
                                                  SizedBox(
                                                    height: height * 0.02,
                                                  ),
                                                  isCalculatedTypeStipulatedValue
                                                      ? Row(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Text(
                                                              "Valor da actividade",
                                                              style: DefaultAppTheme()
                                                                  .titleTextStyle(),
                                                            ),
                                                            Text(
                                                              activityValueTypeControler
                                                                  .text,
                                                              style: DefaultAppTheme()
                                                                  .titleTextStyle(),
                                                            ),
                                                          ],
                                                        )
                                                      : const SizedBox.shrink(),
                                                ],
                                              )
                                            : const SizedBox.shrink(),
                                        SizedBox(
                                          height: height * 0.02,
                                        ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Conforta-se a Norte com:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(confortNortControler.text,
                                        //         style: DefaultAppTheme()
                                        //             .titleTextStyle()),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Conforta-se a Sul com:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(confortSulControler.text,
                                        //         style: DefaultAppTheme()
                                        //             .titleTextStyle()),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Conforta-se a Este com:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(confortEsteControler.text,
                                        //         style: DefaultAppTheme()
                                        //             .titleTextStyle()),
                                        //   ],
                                        // ),
                                        // SizedBox(
                                        //   height: height * 0.02,
                                        // ),
                                        // Row(
                                        //   crossAxisAlignment:
                                        //       CrossAxisAlignment.start,
                                        //   mainAxisAlignment:
                                        //       MainAxisAlignment.spaceBetween,
                                        //   children: [
                                        //     Text(
                                        //       "Conforta-se a Oeste com:",
                                        //       style: DefaultAppTheme()
                                        //           .titleTextStyle(),
                                        //     ),
                                        //     Text(confortOestControler.text,
                                        //         style: DefaultAppTheme()
                                        //             .titleTextStyle()),
                                        //   ],
                                        // ),
                                      ],
                                    ),
                                  ),
                                )
                              : loadMapData
                                  ? AnimatedOpacity(
                                      opacity: loadMapData ? 1.0 : 0.0,
                                      duration: const Duration(seconds: 1),
                                      child: Padding(
                                          padding: EdgeInsets.only(
                                              left: 10, right: 10, top: 10),
                                          child: Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.start,
                                              children: [
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Text(
                                                        "Marque os pontos do terreno",
                                                        style: DefaultAppTheme()
                                                            .formInputTextSizedStyle(
                                                                18.0)),
                                                    SizedBox(
                                                      width: width * 0.02,
                                                    ),
                                                    InkWell(
                                                      onTap: () {
                                                        loading
                                                            ? const SizedBox()
                                                            : disableMap(
                                                                loadMapData,
                                                                loadMapDataBuilding);
                                                      },
                                                      child: Image.asset(
                                                        IconApp.editIcon,
                                                        height: 20,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                SizedBox(
                                                  height: height * 0.01,
                                                ),
                                                InkWell(
                                                  onTap: () {
                                                    setState(() {
                                                      markers.removeLast();
                                                      lstLandlocation
                                                          .removeLast();
                                                      loactionTestList
                                                          .removeLast();
                                                      loactionTestListLandCalcArea
                                                          .removeLast();
                                                      markerId = markerId - 1;
                                                    });
                                                  },
                                                  child: Container(
                                                    width: width * 0.2,
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    decoration: DefaultAppTheme()
                                                        .infoDescriptionContainerStyle(),
                                                    child: Center(
                                                      child:
                                                          Icon(Ionicons.reload),
                                                    ),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: height * 0.02,
                                                ),
                                                SizedBox(
                                                  height: height * 0.5,
                                                  // child: HomePage(),
                                                  child: currentLocationLoading
                                                      ? Align(
                                                          alignment: Alignment
                                                              .topCenter,
                                                          child: Container(
                                                            height: 24,
                                                            child: Text(
                                                                "Carregando dados do mapa, aguarde...",
                                                                style: DefaultAppTheme()
                                                                    .descriptionSizedTextStyle(
                                                                        14.0)),
                                                          ),
                                                        )
                                                      : GoogleMap(
                                                          mapType:
                                                              MapType.satellite,
                                                          myLocationButtonEnabled:
                                                              true,
                                                          myLocationEnabled:
                                                              true,
                                                          compassEnabled: true,
                                                          initialCameraPosition:
                                                              CameraPosition(
                                                            target: LatLng(
                                                                locationLat,
                                                                locationLog),
                                                            zoom: 35.6746,
                                                          ),
                                                          onMapCreated:
                                                              (controller) {
                                                            _controller
                                                                .complete(
                                                                    controller);
                                                            setState(() {
                                                              takeMapPicture =
                                                                  false;
                                                            });
                                                          },
                                                          markers:
                                                              takeMapPicture
                                                                  ? Set.from(
                                                                      markers1)
                                                                  : Set.from(
                                                                      markers),
                                                          onTap:
                                                              (LatLng latlang) {
                                                            print(
                                                                "Add multi markers $latlang");
                                                            Marker newMarker =
                                                                Marker(
                                                              markerId: MarkerId(
                                                                  "$markerId"),
                                                              position: LatLng(
                                                                  latlang
                                                                      .latitude,
                                                                  latlang
                                                                      .longitude),
                                                              infoWindow:
                                                                  InfoWindow(
                                                                      title:
                                                                          '$markerIdº Posição'),
                                                              icon: BitmapDescriptor
                                                                  .defaultMarkerWithHue(
                                                                BitmapDescriptor
                                                                    .hueRed,
                                                              ),
                                                            );

                                                            setState(() {
                                                              markers.add(
                                                                  newMarker);
                                                              markerId =
                                                                  markerId + 1;
                                                              lstLandlocation
                                                                  .add(latlang);
                                                              loactionTestList
                                                                  .add([
                                                                latlang
                                                                    .longitude,
                                                                latlang
                                                                    .latitude,
                                                              ]);
                                                              loactionTestListLandCalcArea
                                                                  .add([
                                                                latlang
                                                                    .latitude,
                                                                latlang
                                                                    .longitude
                                                              ]);
                                                            });
                                                          },
                                                          polygons: {
                                                            Polygon(
                                                              polygonId:
                                                                  const PolygonId(
                                                                      "1"),
                                                              fillColor: const Color(
                                                                      0xFF006491)
                                                                  .withOpacity(
                                                                      0.1),
                                                              strokeWidth: 2,
                                                              points: lstLandlocation
                                                                      .isEmpty
                                                                  ? testLandlocation
                                                                  : lstLandlocation,
                                                            ),
                                                          },
                                                        ),
                                                )
                                              ])))
                                  : loadMapDataBuilding
                                      ? MapArea().mapHome(
                                          loadMapDataBuilding,
                                          loadMapData,
                                          disableMap,
                                          width,
                                          height,
                                          reloadBuildingMap,
                                          currentLocationLoading,
                                          LatLng(locationLat, locationLog),
                                          _controllerBuilding,
                                          markersBuilding,
                                          markerIdBuilding,
                                          trackCurentTrackMarker,
                                          lstLandlocationBuilding,
                                          testLandlocationBuilding,
                                          loactionTestListBuilding)
                                      : AnimatedOpacity(
                                          opacity: confimationPage ? 0.0 : 1.0,
                                          duration:
                                              const Duration(seconds: 900),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             provinceLoading
                                              //                 ? 'Carregando província'
                                              //                 : 'Província'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     Container(
                                              //       decoration: BoxDecoration(
                                              //         borderRadius:
                                              //             BorderRadius.circular(
                                              //                 10),
                                              //         color: DefaultAppTheme
                                              //             .bgInputColor,
                                              //       ),
                                              //       child: Column(
                                              //         children: [
                                              //           GestureDetector(
                                              //             onTap: () {
                                              //               setState(() {
                                              //                 isStrechedDropDown1 =
                                              //                     false;
                                              //                 isStrechedDropDown2 =
                                              //                     false;
                                              //                 isStrechedDropDown3 =
                                              //                     false;
                                              //                 isStrechedDropDown5 =
                                              //                     false;
                                              //                 isStrechedDropDown =
                                              //                     !isStrechedDropDown;
                                              //               });
                                              //             },
                                              //             child: Container(
                                              //                 height: height *
                                              //                     0.060,
                                              //                 width: double
                                              //                     .infinity,
                                              //                 padding: EdgeInsets
                                              //                     .only(
                                              //                         right:
                                              //                             10),
                                              //                 // constraints: BoxConstraints(
                                              //                 //     // minHeight: 45,
                                              //                 //     // minWidth: double.infinity,
                                              //                 //     ),
                                              //                 // alignment: Alignment.center,
                                              //                 child: Row(
                                              //                   mainAxisAlignment:
                                              //                       MainAxisAlignment
                                              //                           .spaceBetween,
                                              //                   children: [
                                              //                     Expanded(
                                              //                       child:
                                              //                           Padding(
                                              //                         padding: const EdgeInsets
                                              //                             .symmetric(
                                              //                             horizontal:
                                              //                                 20,
                                              //                             vertical:
                                              //                                 10),
                                              //                         child:
                                              //                             Text(
                                              //                           provinciTextControl,
                                              //                         ),
                                              //                       ),
                                              //                     ),
                                              //                     GestureDetector(
                                              //                         onTap:
                                              //                             () {
                                              //                           setState(
                                              //                               () {
                                              //                             isStrechedDropDown =
                                              //                                 !isStrechedDropDown;
                                              //                           });
                                              //                         },
                                              //                         child: Image
                                              //                             .asset(
                                              //                           isStrechedDropDown
                                              //                               ? IconApp.arrowUpCircle
                                              //                               : IconApp.arrowDownCircle,
                                              //                           height:
                                              //                               20,
                                              //                         )),
                                              //                   ],
                                              //                 )),
                                              //           ),
                                              //           ExpandedSection(
                                              //             expand:
                                              //                 isStrechedDropDown,
                                              //             height: 100,
                                              //             child: MyScrollbar(
                                              //               builder: (context, scrollController2) => ListView
                                              //                   .builder(
                                              //                       padding:
                                              //                           EdgeInsets
                                              //                               .all(
                                              //                                   0),
                                              //                       controller:
                                              //                           scrollController2,
                                              //                       shrinkWrap:
                                              //                           true,
                                              //                       itemCount:
                                              //                           provinceList
                                              //                               .length,
                                              //                       itemBuilder:
                                              //                           (context,
                                              //                               index) {
                                              //                         return RadioListTile(
                                              //                             title: Text(provinceList[index]
                                              //                                 .description
                                              //                                 .toString()),
                                              //                             value:
                                              //                                 index,
                                              //                             groupValue:
                                              //                                 groupValue,
                                              //                             onChanged:
                                              //                                 (val) {
                                              //                               setState(() {
                                              //                                 groupValue = val!;
                                              //                                 provinciTextControl = provinceList[index].description.toString();
                                              //                                 groupValueProvinceCode = provinceList[index].code.toString();

                                              //                                 setState(() {
                                              //                                   municipioModel = [];
                                              //                                   municipioTypeControllerText = 'Selecione o município';
                                              //                                   // groupValue1 =0;
                                              //                                 });

                                              //                                 getMunicipio(groupValueProvinceCode);
                                              //                               });
                                              //                             });
                                              //                       }),
                                              //             ),
                                              //           )
                                              //         ],
                                              //       ),
                                              //     ),
                                              //   ],
                                              // ),
                                              // SizedBox(height: height * 0.01),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             muniLoading
                                              //                 ? 'Carregando município'
                                              //                 : 'Município'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     Container(
                                              //       decoration: BoxDecoration(
                                              //         borderRadius:
                                              //             BorderRadius.circular(
                                              //                 10),
                                              //         color: DefaultAppTheme
                                              //             .bgInputColor,
                                              //       ),
                                              //       child: Column(
                                              //         children: [
                                              //           GestureDetector(
                                              //             onTap: () {
                                              //               setState(() {
                                              //                 isStrechedDropDown =
                                              //                     false;
                                              //                 isStrechedDropDown2 =
                                              //                     false;
                                              //                 isStrechedDropDown3 =
                                              //                     false;
                                              //                 isStrechedDropDown5 =
                                              //                     false;
                                              //                 isStrechedDropDown1 =
                                              //                     !isStrechedDropDown1;
                                              //               });
                                              //             },
                                              //             child: Container(
                                              //                 height: height *
                                              //                     0.060,
                                              //                 width: double
                                              //                     .infinity,
                                              //                 padding: EdgeInsets
                                              //                     .only(
                                              //                         right:
                                              //                             10),
                                              //                 // constraints: BoxConstraints(
                                              //                 //     // minHeight: 45,
                                              //                 //     // minWidth: double.infinity,
                                              //                 //     ),
                                              //                 // alignment: Alignment.center,
                                              //                 child: Row(
                                              //                   mainAxisAlignment:
                                              //                       MainAxisAlignment
                                              //                           .spaceBetween,
                                              //                   children: [
                                              //                     Expanded(
                                              //                       child:
                                              //                           Padding(
                                              //                         padding: const EdgeInsets
                                              //                             .symmetric(
                                              //                             horizontal:
                                              //                                 20,
                                              //                             vertical:
                                              //                                 10),
                                              //                         child:
                                              //                             Text(
                                              //                           municipioTypeControllerText,
                                              //                         ),
                                              //                       ),
                                              //                     ),
                                              //                     GestureDetector(
                                              //                         onTap:
                                              //                             () {
                                              //                           setState(
                                              //                               () {
                                              //                             isStrechedDropDown1 =
                                              //                                 !isStrechedDropDown1;
                                              //                           });
                                              //                         },
                                              //                         child: Image
                                              //                             .asset(
                                              //                           isStrechedDropDown1
                                              //                               ? IconApp.arrowUpCircle
                                              //                               : IconApp.arrowDownCircle,
                                              //                           height:
                                              //                               20,
                                              //                         )),
                                              //                   ],
                                              //                 )),
                                              //           ),
                                              //           ExpandedSection(
                                              //             expand:
                                              //                 isStrechedDropDown1,
                                              //             height: 100,
                                              //             child: MyScrollbar(
                                              //               builder: (context, scrollController2) => ListView
                                              //                   .builder(
                                              //                       padding:
                                              //                           EdgeInsets
                                              //                               .all(
                                              //                                   0),
                                              //                       controller:
                                              //                           scrollController2,
                                              //                       shrinkWrap:
                                              //                           true,
                                              //                       itemCount:
                                              //                           municipioModel
                                              //                               .length,
                                              //                       itemBuilder:
                                              //                           (context,
                                              //                               index) {
                                              //                         return RadioListTile(
                                              //                             title: Text(municipioModel[index]
                                              //                                 .nomeMunicipio
                                              //                                 .toString()),
                                              //                             value:
                                              //                                 index,
                                              //                             groupValue:
                                              //                                 groupValue1,
                                              //                             onChanged:
                                              //                                 (val) {
                                              //                               setState(() {
                                              //                                 groupValue1 = val!;
                                              //                                 municipioTypeControllerText = municipioModel[index].nomeMunicipio.toString();
                                              //                                 // if (municipioTypeControllerText ==
                                              //                                 //     'Inhambane') {
                                              //                                 //   groupValueMunCode =
                                              //                                 //       '41';
                                              //                                 // } else {
                                              //                                 //   groupValueMunCode =
                                              //                                 //       '48';
                                              //                                 // }
                                              //                                 bairroModel = [];
                                              //                                 groupValueMunCode = municipioModel[index].idMunicipio.toString();
                                              //                                 getBairros(municipioModel[index].idMunicipio);
                                              //                               });
                                              //                             });
                                              //                       }),
                                              //             ),
                                              //           )
                                              //         ],
                                              //       ),
                                              //     ),
                                              //   ],
                                              // ),
                                              // SizedBox(height: height * 0.01),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             bairroLoading
                                              //                 ? 'Carregando bairos'
                                              //                 : 'Bairro'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     Container(
                                              //       decoration: BoxDecoration(
                                              //         borderRadius:
                                              //             BorderRadius.circular(
                                              //                 10),
                                              //         color: DefaultAppTheme
                                              //             .bgInputColor,
                                              //       ),
                                              //       child: Column(
                                              //         children: [
                                              //           GestureDetector(
                                              //             onTap: () {
                                              //               setState(() {
                                              //                 isStrechedDropDown1 =
                                              //                     false;
                                              //                 isStrechedDropDown2 =
                                              //                     false;
                                              //                 isStrechedDropDown =
                                              //                     false;
                                              //                 isStrechedDropDown3 =
                                              //                     !isStrechedDropDown3;
                                              //               });
                                              //             },
                                              //             child: Container(
                                              //                 height: height *
                                              //                     0.060,
                                              //                 width: double
                                              //                     .infinity,
                                              //                 padding: EdgeInsets
                                              //                     .only(
                                              //                         right:
                                              //                             10),
                                              //                 // constraints: BoxConstraints(
                                              //                 //     // minHeight: 45,
                                              //                 //     // minWidth: double.infinity,
                                              //                 //     ),
                                              //                 // alignment: Alignment.center,
                                              //                 child: Row(
                                              //                   mainAxisAlignment:
                                              //                       MainAxisAlignment
                                              //                           .spaceBetween,
                                              //                   children: [
                                              //                     Expanded(
                                              //                       child:
                                              //                           Padding(
                                              //                         padding: const EdgeInsets
                                              //                             .symmetric(
                                              //                             horizontal:
                                              //                                 20,
                                              //                             vertical:
                                              //                                 10),
                                              //                         child:
                                              //                             Text(
                                              //                           bairroTextControl,
                                              //                         ),
                                              //                       ),
                                              //                     ),
                                              //                     GestureDetector(
                                              //                         onTap:
                                              //                             () {
                                              //                           setState(
                                              //                               () {
                                              //                             isStrechedDropDown3 =
                                              //                                 !isStrechedDropDown3;
                                              //                           });
                                              //                         },
                                              //                         child: Image
                                              //                             .asset(
                                              //                           isStrechedDropDown3
                                              //                               ? IconApp.arrowUpCircle
                                              //                               : IconApp.arrowDownCircle,
                                              //                           height:
                                              //                               20,
                                              //                         )),
                                              //                   ],
                                              //                 )),
                                              //           ),
                                              //           ExpandedSection(
                                              //             expand:
                                              //                 isStrechedDropDown3,
                                              //             height: 100,
                                              //             child: MyScrollbar(
                                              //               builder: (context, scrollController2) => ListView
                                              //                   .builder(
                                              //                       padding:
                                              //                           EdgeInsets
                                              //                               .all(
                                              //                                   0),
                                              //                       controller:
                                              //                           scrollController2,
                                              //                       shrinkWrap:
                                              //                           true,
                                              //                       itemCount:
                                              //                           bairroModel
                                              //                               .length,
                                              //                       itemBuilder:
                                              //                           (context,
                                              //                               index) {
                                              //                         return RadioListTile(
                                              //                             title: Text(bairroModel[index]
                                              //                                 .nomeBairro
                                              //                                 .toString()),
                                              //                             value:
                                              //                                 index,
                                              //                             groupValue:
                                              //                                 groupValue3,
                                              //                             onChanged:
                                              //                                 (val) {
                                              //                               setState(() {
                                              //                                 groupValue3 = val!;
                                              //                                 bairroTextControl = bairroModel[index].nomeBairro.toString();
                                              //                                 bairroController.text = bairroModel[index].nomeBairro.toString();
                                              //                               });
                                              //                             });
                                              //                       }),
                                              //             ),
                                              //           )
                                              //         ],
                                              //       ),
                                              //     ),
                                              //   ],
                                              // ),
                                              // SizedBox(height: height * 0.01),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             assetsLoading
                                              //                 ? "Carrengando dados"
                                              //                 : 'Finalidade'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     Container(
                                              //       decoration: BoxDecoration(
                                              //         borderRadius:
                                              //             BorderRadius.circular(
                                              //                 10),
                                              //         color: DefaultAppTheme
                                              //             .bgInputColor,
                                              //       ),
                                              //       child: Column(
                                              //         children: [
                                              //           GestureDetector(
                                              //             onTap: () {
                                              //               setState(() {
                                              //                 isStrechedDropDown1 =
                                              //                     false;
                                              //                 isStrechedDropDown =
                                              //                     false;
                                              //                 isStrechedDropDown3 =
                                              //                     false;
                                              //                 isStrechedDropDown2 =
                                              //                     !isStrechedDropDown2;
                                              //               });
                                              //             },
                                              //             child: Container(
                                              //                 height: height *
                                              //                     0.060,
                                              //                 width: double
                                              //                     .infinity,
                                              //                 padding: EdgeInsets
                                              //                     .only(
                                              //                         right:
                                              //                             10),
                                              //                 // constraints: BoxConstraints(
                                              //                 //     // minHeight: 45,
                                              //                 //     // minWidth: double.infinity,
                                              //                 //     ),
                                              //                 // alignment: Alignment.center,
                                              //                 child: Row(
                                              //                   mainAxisAlignment:
                                              //                       MainAxisAlignment
                                              //                           .spaceBetween,
                                              //                   children: [
                                              //                     Expanded(
                                              //                       child:
                                              //                           Padding(
                                              //                         padding: const EdgeInsets
                                              //                             .symmetric(
                                              //                             horizontal:
                                              //                                 20,
                                              //                             vertical:
                                              //                                 10),
                                              //                         child:
                                              //                             Text(
                                              //                           purposeRopertyControllerText,
                                              //                         ),
                                              //                       ),
                                              //                     ),
                                              //                     GestureDetector(
                                              //                         onTap:
                                              //                             () {
                                              //                           setState(
                                              //                               () {
                                              //                             isStrechedDropDown2 =
                                              //                                 !isStrechedDropDown2;
                                              //                           });
                                              //                         },
                                              //                         child: Image
                                              //                             .asset(
                                              //                           isStrechedDropDown2
                                              //                               ? IconApp.arrowUpCircle
                                              //                               : IconApp.arrowDownCircle,
                                              //                           height:
                                              //                               20,
                                              //                         )),
                                              //                   ],
                                              //                 )),
                                              //           ),
                                              //           ExpandedSection(
                                              //             expand:
                                              //                 isStrechedDropDown2,
                                              //             height: 100,
                                              //             child: MyScrollbar(
                                              //               builder: (context, scrollController2) => ListView
                                              //                   .builder(
                                              //                       padding:
                                              //                           EdgeInsets
                                              //                               .all(
                                              //                                   0),
                                              //                       controller:
                                              //                           scrollController2,
                                              //                       shrinkWrap:
                                              //                           true,
                                              //                       itemCount:
                                              //                           finalidadeList
                                              //                               .length,
                                              //                       itemBuilder:
                                              //                           (context,
                                              //                               index) {
                                              //                         return RadioListTile(
                                              //                             title: Text(finalidadeList[index]
                                              //                                 .description
                                              //                                 .toString()),
                                              //                             value:
                                              //                                 index,
                                              //                             groupValue:
                                              //                                 groupValue2,
                                              //                             onChanged:
                                              //                                 (val) {
                                              //                               setState(() {
                                              //                                 groupValue2 = val!;
                                              //                                 purposeRopertyControllerText = finalidadeList[index].description.toString();
                                              //                                 purposeRopertyControllerTextValue = finalidadeList[index].description.toString();
                                              //                               });
                                              //                             });
                                              //                       }),
                                              //             ),
                                              //           )
                                              //         ],
                                              //       ),
                                              //     ),
                                              //   ],
                                              // ),

                                              SizedBox(height: height * 0.01),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.start,
                                                children: [
                                                  CustomInput()
                                                      .defaultFormInputLabal(
                                                          'Acesso'),
                                                  SizedBox(
                                                      height: height * 0.003),
                                                  Container(
                                                    decoration: BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              10),
                                                      color: DefaultAppTheme
                                                          .bgInputColor,
                                                    ),
                                                    child: Column(
                                                      children: [
                                                        GestureDetector(
                                                          onTap: () {
                                                            setState(() {
                                                              isStrechedDropDown1 =
                                                                  false;
                                                              isStrechedDropDown =
                                                                  false;
                                                              isStrechedDropDown3 =
                                                                  false;
                                                              isStrechedDropDown5 =
                                                                  !isStrechedDropDown5;
                                                            });
                                                          },
                                                          child: Container(
                                                              height: height *
                                                                  0.060,
                                                              width: double
                                                                  .infinity,
                                                              padding: EdgeInsets
                                                                  .only(
                                                                      right:
                                                                          10),
                                                              // constraints: BoxConstraints(
                                                              //     // minHeight: 45,
                                                              //     // minWidth: double.infinity,
                                                              //     ),
                                                              // alignment: Alignment.center,
                                                              child: Row(
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                children: [
                                                                  Expanded(
                                                                    child:
                                                                        Padding(
                                                                      padding: const EdgeInsets
                                                                          .symmetric(
                                                                          horizontal:
                                                                              20,
                                                                          vertical:
                                                                              10),
                                                                      child:
                                                                          Text(
                                                                        accessControllerText,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  GestureDetector(
                                                                      onTap:
                                                                          () {
                                                                        setState(
                                                                            () {
                                                                          isStrechedDropDown5 =
                                                                              !isStrechedDropDown5;
                                                                        });
                                                                      },
                                                                      child: Image
                                                                          .asset(
                                                                        isStrechedDropDown5
                                                                            ? IconApp.arrowUpCircle
                                                                            : IconApp.arrowDownCircle,
                                                                        height:
                                                                            20,
                                                                      )),
                                                                ],
                                                              )),
                                                        ),
                                                        ExpandedSection(
                                                          expand:
                                                              isStrechedDropDown5,
                                                          height: 100,
                                                          child: MyScrollbar(
                                                            builder: (context, scrollController2) => ListView
                                                                .builder(
                                                                    padding:
                                                                        EdgeInsets
                                                                            .all(
                                                                                0),
                                                                    controller:
                                                                        scrollController2,
                                                                    shrinkWrap:
                                                                        true,
                                                                    itemCount:
                                                                        accessList
                                                                            .length,
                                                                    itemBuilder:
                                                                        (context,
                                                                            index) {
                                                                      return RadioListTile(
                                                                          title: Text(accessList[index]
                                                                              .toString()),
                                                                          value:
                                                                              index,
                                                                          groupValue:
                                                                              groupValue4,
                                                                          onChanged:
                                                                              (val) {
                                                                            setState(() {
                                                                              groupValue4 = val!;
                                                                              accessControllerText = accessList[index];
                                                                              accessControllerTextValue = accessList[index];
                                                                            });
                                                                          });
                                                                    }),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: height * 0.01),
                                              Align(
                                                alignment: Alignment.topLeft,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    CustomInput()
                                                        .defaultFormInputLabal(
                                                            'O terreno é baldio?'),
                                                    SizedBox(
                                                        height: height * 0.003),
                                                    Row(
                                                      children: [
                                                        Expanded(
                                                          child: ListTile(
                                                            title: Text("Sim"),
                                                            leading: Radio(
                                                              activeColor:
                                                                  DefaultAppTheme
                                                                      .baseColor,
                                                              value: 'Sim',
                                                              groupValue:
                                                                  _character,
                                                              onChanged:
                                                                  (String?
                                                                      value) {
                                                                setState(() {
                                                                  isNotWasteland =
                                                                      false;
                                                                  _character =
                                                                      value!;
                                                                  loadMapDataBuilding =
                                                                      false;
                                                                });
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        Expanded(
                                                          child: ListTile(
                                                            title: Text("Não"),
                                                            leading: Radio(
                                                              activeColor:
                                                                  DefaultAppTheme
                                                                      .baseColor,
                                                              value: 'Não',
                                                              groupValue:
                                                                  _character,
                                                              onChanged:
                                                                  (String?
                                                                      value) {
                                                                setState(() {
                                                                  isNotWasteland =
                                                                      true;
                                                                  _character =
                                                                      value!;
                                                                });
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(height: height * 0.01),
                                              isNotWasteland
                                                  ? Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        CustomInput()
                                                            .defaultFormInputLabal(
                                                                'Ano de construção'),
                                                        SizedBox(
                                                            height:
                                                                height * 0.003),
                                                        CustomInput()
                                                            .defaultFormInput(
                                                          height,
                                                          width,
                                                          strDateControlerText,
                                                          'number',
                                                          4,
                                                        ),
                                                        SizedBox(
                                                            height:
                                                                height * 0.01),
                                                        Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              CustomInput()
                                                                  .defaultFormInputLabal(
                                                                      'Tipo de valor de actividade'),
                                                              SizedBox(
                                                                  height:
                                                                      height *
                                                                          0.003),
                                                              ToggleButtons(
                                                                direction: vertical
                                                                    ? Axis
                                                                        .vertical
                                                                    : Axis
                                                                        .horizontal,
                                                                onPressed: (int
                                                                    index) {
                                                                  setState(() {
                                                                    isCalculatedTypeStipulatedValue =
                                                                        index ==
                                                                                0
                                                                            ? false
                                                                            : true;
                                                                    stringTypeStipulatedID =
                                                                        index
                                                                            .toString();
                                                                    stringTypeStipulatedValue = index ==
                                                                            0
                                                                        ? 'Calculado'
                                                                        : 'Estipulado';
                                                                    for (int i =
                                                                            0;
                                                                        i < _selectedTypeStipulatedValue.length;
                                                                        i++) {
                                                                      // if(i == index){
                                                                      //   print("Verify selected fiedl ${getValueType[i]}")
                                                                      // }

                                                                      _selectedTypeStipulatedValue[
                                                                              i] =
                                                                          i ==
                                                                              index;
                                                                    }
                                                                  });
                                                                },
                                                                borderRadius:
                                                                    const BorderRadius
                                                                        .all(
                                                                        Radius.circular(
                                                                            8)),
                                                                selectedBorderColor:
                                                                    DefaultAppTheme
                                                                        .baseColor,
                                                                selectedColor:
                                                                    Colors
                                                                        .white,
                                                                fillColor:
                                                                    DefaultAppTheme
                                                                        .baseColor,
                                                                color: DefaultAppTheme
                                                                    .titleTextColor,
                                                                constraints:
                                                                    const BoxConstraints(
                                                                  minHeight:
                                                                      40.0,
                                                                  minWidth:
                                                                      80.0,
                                                                ),
                                                                isSelected:
                                                                    _selectedTypeStipulatedValue,
                                                                children:
                                                                    getValueType,
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height: height * 0.02,
                                                        ),
                                                        isCalculatedTypeStipulatedValue
                                                            ? Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  CustomInput()
                                                                      .defaultFormInputLabal(
                                                                          'Indique o valor'),
                                                                  SizedBox(
                                                                      height: height *
                                                                          0.003),
                                                                  CustomInput()
                                                                      .defaultFormInput(
                                                                          height,
                                                                          width,
                                                                          activityValueTypeControler,
                                                                          'number',
                                                                          255)
                                                                ],
                                                              )
                                                            : SizedBox.shrink(),
                                                      ],
                                                    )
                                                  : const SizedBox.shrink(),
                                              SizedBox(
                                                height: height * 0.02,
                                              ),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             'Conforta-se a Norte com:'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     CustomInput()
                                              //         .defaultFormInput(
                                              //             height,
                                              //             width,
                                              //             confortNortControler,
                                              //             'text',
                                              //             255)
                                              //   ],
                                              // ),
                                              // SizedBox(
                                              //   height: height * 0.02,
                                              // ),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             'Conforta-se a Sul com:'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     CustomInput()
                                              //         .defaultFormInput(
                                              //             height,
                                              //             width,
                                              //             confortSulControler,
                                              //             'text',
                                              //             255)
                                              //   ],
                                              // ),
                                              // SizedBox(
                                              //   height: height * 0.02,
                                              // ),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             'Conforta-se a Este com:'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     CustomInput()
                                              //         .defaultFormInput(
                                              //             height,
                                              //             width,
                                              //             confortEsteControler,
                                              //             'text',
                                              //             255)
                                              //   ],
                                              // ),
                                              // SizedBox(
                                              //   height: height * 0.02,
                                              // ),
                                              // Column(
                                              //   crossAxisAlignment:
                                              //       CrossAxisAlignment.start,
                                              //   mainAxisAlignment:
                                              //       MainAxisAlignment.start,
                                              //   children: [
                                              //     CustomInput()
                                              //         .defaultFormInputLabal(
                                              //             'Conforta-se a Oeste com:'),
                                              //     SizedBox(
                                              //         height: height * 0.003),
                                              //     CustomInput()
                                              //         .defaultFormInput(
                                              //             height,
                                              //             width,
                                              //             confortOestControler,
                                              //             'text',
                                              //             255)
                                              //   ],
                                              // ),
                                              // SizedBox(height: height * 0.01),
                                              // Align(
                                              //   alignment: Alignment.centerLeft,
                                              //   child: Column(
                                              //     crossAxisAlignment:
                                              //         CrossAxisAlignment.start,
                                              //     mainAxisAlignment:
                                              //         MainAxisAlignment.start,
                                              //     children: [
                                              //       CustomInput()
                                              //           .defaultFormInputLabal(
                                              //               'Imagem da casa'),
                                              //       SizedBox(
                                              //           height: height * 0.003),
                                              //       SizedBox(
                                              //         width: width * 0.45,
                                              //         child:
                                              //             ElevatedButton.icon(
                                              //           icon: isImage
                                              //               ? Icon(
                                              //                   Ionicons
                                              //                       .checkbox,
                                              //                   color: DefaultAppTheme
                                              //                       .baseOpacityColor,
                                              //                 )
                                              //               : Icon(
                                              //                   Ionicons
                                              //                       .camera_sharp,
                                              //                   color: Colors
                                              //                       .white,
                                              //                 ),
                                              //           style: DefaultAppTheme()
                                              //               .buttonFormUploadStyle(),
                                              //           label: Padding(
                                              //             padding:
                                              //                 const EdgeInsets
                                              //                     .fromLTRB(5,
                                              //                     10, 20, 10),
                                              //             child: loading
                                              //                 ? LoadingIndicator
                                              //                     .simpleLoading()
                                              //                 : Text(
                                              //                     isImage
                                              //                         ? "Carregado"
                                              //                         : "Foto",
                                              //                     style: TextStyle(
                                              //                         color: Colors
                                              //                             .white,
                                              //                         fontSize:
                                              //                             12),
                                              //                   ),
                                              //           ),
                                              //           onPressed: () {
                                              //             realCamera();
                                              //             // cameraImage();
                                              //           },
                                              //         ),
                                              //       ),
                                              //     ],
                                              //   ),
                                              // ),
                                              // SizedBox(height: height * 0.01),
                                              // SingleChildScrollView(
                                              //   scrollDirection: Axis.horizontal,
                                              //   child: Row(
                                              //     crossAxisAlignment:
                                              //         CrossAxisAlignment.start,
                                              //     children: [
                                              //       for (var item
                                              //           in trackLocationWidgetList)
                                              //         Padding(
                                              //           padding: EdgeInsets.only(
                                              //               left: 8),
                                              //           child: InkWell(
                                              //             onTap: () => item[
                                              //                         'disabled'] ==
                                              //                     false
                                              //                 ? startTrackLocation(
                                              //                     item)
                                              //                 : const SizedBox
                                              //                     .shrink(),
                                              //             child: Container(
                                              //               padding:
                                              //                   const EdgeInsets
                                              //                       .all(8.0),
                                              //               decoration: item[
                                              //                           'loaded'] ==
                                              //                       true
                                              //                   ? DefaultAppTheme()
                                              //                       .infoDescriptionContainerStyleSuccess()
                                              //                   : DefaultAppTheme()
                                              //                       .infoDescriptionContainerStyle(),
                                              //               child: Center(
                                              //                 child: item['is_loading'] ==
                                              //                         true
                                              //                     ? LoadingIndicator
                                              //                         .simpleLoading(
                                              //                             color: Colors
                                              //                                 .black)
                                              //                     : Icon(
                                              //                         Ionicons
                                              //                             .location,
                                              //                         color: item['loaded'] ==
                                              //                                 true
                                              //                             ? DefaultAppTheme
                                              //                                 .baseColor
                                              //                             : DefaultAppTheme
                                              //                                 .immobileBoxColor,
                                              //                       ),
                                              //               ),
                                              //             ),
                                              //           ),
                                              //         ),
                                              //       SizedBox(
                                              //         width: MediaQuery.of(context)
                                              //                 .size
                                              //                 .width *
                                              //             0.009,
                                              //       ),
                                              //       InkWell(
                                              //         onTap: () =>
                                              //             addDataLoacationTrack(),
                                              //         child: Container(
                                              //           padding:
                                              //               const EdgeInsets.all(
                                              //                   8.0),
                                              //           decoration: DefaultAppTheme()
                                              //               .infoDescriptionContainerStyle(),
                                              //           child: Center(
                                              //             child: Icon(Ionicons.add),
                                              //           ),
                                              //         ),
                                              //       )
                                              //     ],
                                              //   ),
                                              // ),
                                              //
                                              // SizedBox(height: height * 0.03),
                                            ],
                                          ),
                                        ),
                ),
              ),
              SizedBox(height: height * 0.02),
              savedSuccess
                  ? SizedBox.shrink()
                  : SizedBox(
                      width: width * 1,
                      child: ElevatedButton.icon(
                        icon: const SizedBox.shrink(),
                        style: DefaultAppTheme().buttonFormStyle(),
                        label: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                          child: loading
                              ? LoadingIndicator.simpleLoading()
                              : Text(
                                  savedError
                                      ? "Voltar"
                                      : confimationPage
                                          ? "Confirmo"
                                          : loadMapData
                                              ? isNotWasteland
                                                  ? "Mapa do edifício"
                                                  : loadMapDataBuilding
                                                      ? "Submeter"
                                                      : "Mapa do terreno"
                                              : "Submeter",
                                  style: TextStyle(
                                      color: Colors.white, fontSize: 15),
                                ),
                        ),
                        onPressed: () {
                          validateFormFields()
                              ? loading
                                  ? SizedBox.shrink()
                                  : savedError
                                      ? setState(() {
                                          animatedHeight = 0;
                                          animatedHeightForm = 0.8;
                                          confimationPage = false;
                                          loadMapData = false;
                                          savedError = false;
                                          savedSuccess = false;
                                        })
                                      : confimationPage
                                          ? sendFormData()
                                          : loadMapData
                                              ? loadMapDataBuilding
                                                  ? setState(() {
                                                      loadMapDataBuilding =
                                                          false;
                                                      loadMapData = false;
                                                      confimationPage = true;
                                                      animatedHeight = 0.5;
                                                      animatedHeightForm = 0;
                                                    })
                                                  : setState(() {
                                                      // takeSnapShot();
                                                      if (isNotWasteland) {
                                                        trackLocation();
                                                        loadMapData = false;
                                                        loadMapDataBuilding =
                                                            true;

                                                        animatedHeight = 0.5;
                                                        animatedHeightForm = 0;
                                                      } else {
                                                        loadMapDataBuilding =
                                                            false;
                                                        loadMapData = false;
                                                        confimationPage = true;
                                                        animatedHeight = 0.5;
                                                        animatedHeightForm = 0;
                                                      }
                                                    })
                                              : setState(() {
                                                  if (loadMapDataBuilding) {
                                                    loadMapDataBuilding = false;
                                                    loadMapData = false;
                                                    confimationPage = true;
                                                    animatedHeight = 0.5;
                                                    animatedHeightForm = 0;
                                                  } else {
                                                    trackLocation();
                                                    loadMapData = true;
                                                    animatedHeight = 0.5;
                                                    animatedHeightForm = 0;
                                                  }
                                                })
                              : const SizedBox();
                        },
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }

  realCamera() async {
    await OpenPicker(ImageSource.camera);
  }

  OpenPicker(ImageSource source) async {
    print("START IMAGE LOAD $source");
    XFile? img = await _picker.pickImage(source: source);
    setState(() {
      image = img;
      isImage = true;
    });
    // Navigator.pop(context);
  }

  getAssets() async {
    setState(() {
      assetsLoading = true;
    });
    var resp = await GenericRequest().getFormAssets();
    var jsonResp = jsonDecode(resp);
    print("Finalidade validade $jsonResp");
    setState(() {
      jsonResp.forEach(
          (item) => finalidadeList.add(FinalidadeModel.fromJson(item)));
    });
    setState(() {
      assetsLoading = false;
    });
  }

  trackCurentTrackMarker(
      LatLng latlang, markerId, markers, lstLandlocation, loactionTestList) {
    Marker newMarker = Marker(
      markerId: MarkerId("${markers.length + 1}"),
      position: LatLng(latlang.latitude, latlang.longitude),
      infoWindow: InfoWindow(title: '${markers.length + 1}º Posição'),
      icon: BitmapDescriptor.defaultMarkerWithHue(
        BitmapDescriptor.hueRed,
      ),
    );
    print("Cordinates $loactionTestList");
    setState(() {
      print("Add markers in building ${markerId}");
      markers.add(newMarker);
      markerId = markerId + 1;
      lstLandlocation.add(latlang);
      loactionTestList.add([
        latlang.longitude,
        latlang.latitude,
      ]);
      loactionTestListBuildCalcArea.add([
        latlang.latitude,
        latlang.longitude,
      ]);
    });
  }

  getBairros(municipio) async {
    setState(() {
      bairroTextControl = 'Selecione o bairro';
      bairroLoading = true;
    });
    var data = <String, dynamic>{};
    data['municipio'] = municipio;
    var resp = await GenericRequest().getBairro(data);
    var jsonData = jsonDecode(resp);

    if (jsonData.containsKey('data')) {
      print("Shoe resp $resp");

      print("Show result bairos ${jsonData['data'][1]}");
      setState(() {
        jsonData['data']
            .forEach((item) => bairroModel.add(BairroModel.fromJson(item)));
        bairroLoading = false;
      });
    } else {
      var snackBar = CustomSnackBar().errorSnackBar(jsonData['message']);
      showSnackBar(snackBar);
      print("Show Error message ");
    }
  }

  getMunicipio(province) async {
    setState(() {
      muniLoading = true;
    });
    var data = <String, dynamic>{};
    data['province'] = province;
    var resp = await GenericRequest().getMunicipio(data);
    var jsonData = jsonDecode(resp);
    print("Show municipios $jsonData");

    setState(() {
      jsonData['data']
          .forEach((item) => municipioModel.add(MunicipioModel.fromJson(item)));
      muniLoading = false;
    });
  }

  getProvinceAssets() async {
    setState(() {
      provinceLoading = true;
    });
    var resp = await GenericRequest().getProvinceAssets();
    var respData = jsonDecode(resp);

    setState(() {
      respData
          .forEach((item) => provinceList.add(ProvinceModel.fromJson(item)));
      provinceLoading = false;
    });
  }

  validateFormFields() {
    if (accessControllerTextValue.isEmpty || groupValueMunCode.isEmpty) {
      var snackBar =
          CustomSnackBar().errorSnackBar('Por favor, preencha todos os campos');
      showSnackBar(snackBar);
      return false;
    } else {
      if (isNotWasteland) {
        if (strDateControlerText.text.isEmpty) {
          var snackBar = CustomSnackBar()
              .errorSnackBar('Por favor, preencha todos os campos');
          showSnackBar(snackBar);
          return false;
        }
        var dateTime = DateTime.now();
        print("Validate data ");
        if (int.parse(strDateControlerText.text) > dateTime.year ||
            int.parse(strDateControlerText.text) < 1970) {
          var snackBar = CustomSnackBar()
              .errorSnackBar('Por favor, insira uma data valida');
          showSnackBar(snackBar);
          return false;
        } else {
          print("Validate amount");
          if (isCalculatedTypeStipulatedValue == true &&
              activityValueTypeControler.text.isEmpty) {
            var snackBar = CustomSnackBar()
                .errorSnackBar('Por favor, preencha todos os campos');
            showSnackBar(snackBar);
            return false;
          } else {
            // if (isImage) {
            //   return true;
            // } else {
            //   var snackBar = CustomSnackBar()
            //       .errorSnackBar('Por favor, tire a foto do terreno');
            //   showSnackBar(snackBar);
            //   return false;
            // }
            return true;
          }
        }
      } else {
        if (isImage) {
          return true;
        } else {
          var snackBar = CustomSnackBar()
              .errorSnackBar('Por favor, tire a foto do terreno');
          showSnackBar(snackBar);
          return false;
        }
      }
    }
  }

  showSnackBar(snackBar) {
    // widget.snakBarKey.currentState!.showSnackBar(snackBar);
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  sendFormData() async {
    if (validateFormFields()) {
      setState(() {
        loading = true;
      });
      await trackLocation();
      SharedPreferences prefs = await SharedPreferences.getInstance();
      var nic = prefs.getString(PreferencesKeys.userNic);
      var formVersion =
          prefs.getInt(PreferencesKeys.matrizPredialFormVersionKey);
      var agente = prefs.getString(PreferencesKeys.stmUserId);
      var formData = <String, dynamic>{};

      loactionTestList.add(loactionTestList[0]);
      if (isNotWasteland) {
        loactionTestListBuilding.add(loactionTestListBuilding[0]);
      }

      FormData data = FormData.fromMap({
        "anexo_img": await MultipartFile.fromFile(
          image!.path,
          filename: image!.name,
        ),
        "map_img": await MultipartFile.fromFile(
          imageSatelite!.path,
          filename: '${UUIDService().formID(formVersion!)}.jpg',
        ),
        "form_id": MultipartFile.fromString(UUIDService().formID(formVersion!)),

        "agente": MultipartFile.fromString(agente!),
        "tipo": MultipartFile.fromString(''),
        "finalidade":
            MultipartFile.fromString(purposeRopertyControllerTextValue),
        "contribuente": MultipartFile.fromString(nic!),
        "im_bairro": MultipartFile.fromString(bairroController.text),
        "im_municipio": MultipartFile.fromString(groupValueMunCode),
        "im_provincia": MultipartFile.fromString(groupValueProvinceCode),
        "longitude": MultipartFile.fromString(locationLog.toString()),
        "latitude": MultipartFile.fromString(locationLat.toString()),
        "location_test": MultipartFile.fromString(jsonEncode(loactionTest)),
        "location_test_list":
            MultipartFile.fromString(jsonEncode(loactionTestList)),
        "pedido_id":
            MultipartFile.fromString(jsonEncode(widget.solicitationId)),
        "location_building_list":
            MultipartFile.fromString(jsonEncode(loactionTestListBuilding)),
        "is_not_wasteland":
            MultipartFile.fromString(jsonEncode(isNotWasteland)),
        "valor_estipulado":
            MultipartFile.fromString(activityValueTypeControler.text),
        "tipo_vp": MultipartFile.fromString(stringTypeStipulatedValue),
        "data_construcao": MultipartFile.fromString(strDateControlerText.text),
        "via_acesso": MultipartFile.fromString(accessControllerTextValue),
        "norte": MultipartFile.fromString(confortNortControler.text),
        "sul": MultipartFile.fromString(confortSulControler.text),
        "este": MultipartFile.fromString(confortEsteControler.text),
        "oeste": MultipartFile.fromString(confortOestControler.text),
        // "im_bairro":MultipartFile.fromString(bairroController.text),
      });

      var resp = await GenericRequest().sendTerrenoData(data);
      if (resp == 200) {
        setState(() {
          savedError = false;
          savedSuccess = true;
          loading = false;
        });
      } else {
        setState(() {
          savedError = true;
          savedSuccess = false;
          loading = false;
        });
      }

      // print("Done Save Form $resp");
    }
  }

  void addDataLoacationTrack() {
    if (trackLocationWidgetList.length != loactionTestList.length) {
      var snackBar = CustomSnackBar().errorSnackBar(
          'Por favor, colete a posição do ${trackLocationWidgetList.length}º ponto.');
      showSnackBar(snackBar);
    } else {
      setState(() {
        trackLocationWidgetList.add({
          "is_loading": false,
          "loaded": false,
          "disabled": false,
        });
      });
    }
  }

  void _addNewContactRow() {
    setState(() {
      _count = _count + 1;
    });
  }

  startTrackLocation(item) async {
    if (!loadLoacationControl) {
      print("Start get location $item");
      setState(() {
        loadLoacationControl = true;
        item['is_loading'] = true;
      });
      await getLoacation();
      setState(() {
        setState(() {
          loadLoacationControl = false;
          item['is_loading'] = false;
          item['loaded'] = true;
          item['disabled'] = true;
        });
      });
      var snackBar = CustomSnackBar().successSnackBar('Posição registada');
      showSnackBar(snackBar);
    }
  }

  getLoacation() async {
    var permission = await LocationConf().verifyPermission();
    if (permission == StatusConstants().locationPermissionEnabled) {
      var requestPermission = await LocationConf().requestPermission();
      if (requestPermission == StatusConstants().locationPermissionAccept) {
        Position position = await LocationServices().determinePosition();
        setState(() {
          // lstLandlocation.add(LatLng(
          //   position.latitude,
          //   position.longitude,
          // ));
          loactionTestList.add([position.latitude, position.longitude]);
          loactionTest
              .add({"lat": position.latitude, "long": position.longitude});
        });
      } else {
        showAlertInfo();
      }
      // Position position =  await LocationServices().determinePosition();
      // print("Get position $position");
    } else {
      await showErrorAlert();
    }
  }

  showAlertInfo() {
    CustomAlertDialog().customWarning(
      context,
      StatusConstants().googleLocationServiceNeeded,
      () => {},
    );
  }

  showErrorAlert() async {
    CustomAlertDialog().customError(
      context,
      'Please enable google location service',
      () => SystemServices().closeAplicattion().then((value) => null),
    );
  }

  trackLocation() async {
    setState(() {
      currentLocationLoading = true;
    });
    var permission = await LocationConf().verifyPermission();
    if (permission == StatusConstants().locationPermissionEnabled) {
      var requestPermission = await LocationConf().requestPermission();
      if (requestPermission == StatusConstants().locationPermissionAccept) {
        Position position = await LocationServices().determinePosition();
        setState(() {
          locationLat = position.latitude;
          locationLog = position.longitude;
        });
      } else {
        showAlertInfo();
      }

      // Position position =  await LocationServices().determinePosition();
      // print("Get position $position");
    } else {
      await showErrorAlert();
    }
    setState(() {
      currentLocationLoading = false;
    });
  }

  showMap() {
    return showModalBottomSheet<dynamic>(
        useRootNavigator: true,
        barrierColor: Colors.black.withOpacity(0.5),
        isScrollControlled: false,
        context: context,
        transitionAnimationController: _animationController,
        builder: (BuildContext bc) {
          return ConstrainedBox(
              constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 5),
              child: SizedBox(
                height: 500,
                // child: HomePage(),
                child: currentLocationLoading
                    ? LoadingIndicator.simpleLoading(color: Colors.blue)
                    : GoogleMap(
                        mapType: MapType.satellite,
                        myLocationButtonEnabled: true,
                        myLocationEnabled: true,
                        compassEnabled: true,
                        initialCameraPosition: CameraPosition(
                          target: LatLng(locationLat, locationLog),
                          zoom: 15.6746,
                        ),
                        onMapCreated: (controller) {
                          _controller.complete(controller);
                        },
                        markers: Set.from(markers),
                        onTap: (LatLng latlang) {
                          print("Add multi markers $latlang");
                          Marker newMarker = Marker(
                            markerId: MarkerId("$markerId"),
                            position:
                                LatLng(latlang.latitude, latlang.longitude),
                            infoWindow: InfoWindow(title: 'Titulo'),
                            icon: BitmapDescriptor.defaultMarkerWithHue(
                              BitmapDescriptor.hueRed,
                            ),
                          );

                          setState(() {
                            markers.add(newMarker);
                            markerId = markerId + 1;
                          });
                        },
                        // polygons: {
                        //   Polygon(
                        //     polygonId: const PolygonId("1"),
                        //     fillColor:
                        //         const Color(0xFF006491)
                        //             .withOpacity(0.1),
                        //     strokeWidth: 2,
                        //     onTap: () {
                        //       print("User tap");
                        //     },
                        //     points: lstLandlocation,
                        //   ),
                        // },
                      ),
              ));
        });
  }

  reloadBuildingMap(markersBuilding, lstLandlocationBuilding,
      loactionTestListBuilding, markerIdBuilding) {
    setState(() {
      markersBuilding.removeLast();
      lstLandlocationBuilding.removeLast();
      loactionTestListBuilding.removeLast();
      markerIdBuilding = markerIdBuilding - 1;
    });
  }

  disableMap(loadMapData, loadMapDataBuilding) {
    setState(() {
      animatedHeight = 0;
      animatedHeightForm = 0.8;
      confimationPage = false;
      loadMapData = false;
      loadMapDataBuilding = false;
    });
  }

  double caluleAreaFromTerrenoPoligon() {
    List<List<dynamic>> coords = loactionTestListLandCalcArea;
    setState(() {
      coords.add(loactionTestListLandCalcArea[0]);
    });
    return LocationServices().polygonArea(coords);
  }

  double caluleAreaFromBuildingPoligon() {
    List<List<dynamic>> coords = loactionTestListBuildCalcArea;
    setState(() {
      coords.add(loactionTestListBuildCalcArea[0]);
    });
    return LocationServices().polygonArea(coords);
  }

  // void takeSnapShot() async {
  //   setState(() {
  //     takeMapPicture = true;
  //   });
  //   GoogleMapController controller = await _controller.future;
  //   final imageBytes = await controller.takeSnapshot();?
  //   // var fileImage = await SystemServices().convertUint8ListTofile(imageBytes!);
  //   setState(() {
  //     // mapImage = Image.memory(imageBytes!);
  //     // imageSatelite = fileImage;
  //   });
  // }
}
