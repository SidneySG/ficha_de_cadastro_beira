import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:ionicons/ionicons.dart';

class MapArea {
  Widget mapHome(
    bool loadMapData,
    bool loadMapDataold,
    dynamic func,
    width,
    height,
    dynamic reloadMap,
    bool currentLocationLoading,
    LatLng mapTarget,
    controller,
    markers,
    markerId,
    dynamic loadLocationMarkerFunc,
    lstLandlocation,
    testLandlocation,
    loactionTestList,
  ) {
    print("The markers in new map $markers");
    return AnimatedOpacity(
        opacity: loadMapData ? 1.0 : 0.0,
        duration: const Duration(seconds: 1),
        child: Padding(
            padding: EdgeInsets.only(left: 10, right: 10, top: 10),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.start, children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Marque os pontos do edifício",
                      style: DefaultAppTheme().formInputTextSizedStyle(18.0)),
                  SizedBox(
                    width: width * 0.02,
                  ),
                  InkWell(
                    onTap: () {
                      loadMapData
                          ? const SizedBox()
                          : func(loadMapDataold, loadMapData);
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
                  reloadMap(
                      markers, lstLandlocation, loactionTestList, markerId);
                },
                child: Container(
                  width: width * 0.2,
                  padding: const EdgeInsets.all(8.0),
                  decoration: DefaultAppTheme().infoDescriptionContainerStyle(),
                  child: Center(
                    child: Icon(Ionicons.reload),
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
                        alignment: Alignment.topCenter,
                        child: Container(
                          height: 24,
                          child: Text("Carregando dados do mapa, aguarde...",
                              style: DefaultAppTheme()
                                  .descriptionSizedTextStyle(14.0)),
                        ),
                      )
                    : GoogleMap(
                        mapType: MapType.satellite,
                        myLocationButtonEnabled: true,
                        myLocationEnabled: true,
                        compassEnabled: true,
                        initialCameraPosition: CameraPosition(
                          target: mapTarget,
                          zoom: 35.6746,
                        ),
                        onMapCreated: (controller1) {
                          controller.complete(controller1);
                        },
                        markers: Set.from(markers),
                        onTap: (LatLng latlang) {
                          print("Add multi markers $latlang");
                          // Marker newMarker = Marker(
                          //   markerId: MarkerId("$markerId"),
                          //   position:
                          //       LatLng(latlang.latitude, latlang.longitude),
                          //   infoWindow: InfoWindow(title: '$markerIdº Posição'),
                          //   icon: BitmapDescriptor.defaultMarkerWithHue(
                          //     BitmapDescriptor.hueRed,
                          //   ),
                          // );

                          loadLocationMarkerFunc(latlang, markerId, markers,
                              lstLandlocation, loactionTestList);
                        },
                        polygons: {
                          Polygon(
                            polygonId: const PolygonId("1"),
                            fillColor: const Color(0xFF006491).withOpacity(0.1),
                            strokeWidth: 2,
                            points: lstLandlocation.isEmpty
                                ? testLandlocation
                                : lstLandlocation,
                          ),
                        },
                      ),
              )
            ])));
  }
}
