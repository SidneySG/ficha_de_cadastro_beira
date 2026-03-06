import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/styles/icons.dart';
import 'package:chokwe_forms/components/widget/loading_indicator.dart';
// import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

class OutdatedPage extends StatefulWidget {
  const OutdatedPage({super.key});

  @override
  State<OutdatedPage> createState() => _OutdatedPageState();
}

class _OutdatedPageState extends State<OutdatedPage> {
  bool loading = false;
  bool _hasCallSupport = false;
  Future<void>? _launched;

  var httpsUri = Uri(
    scheme: 'https',
    host: 'release.speranza.co.mz',
    // port: 3000,
    path: '/stm/mobile/login',
    // queryParameters: {'search': 'blue', 'limit': '10'}
  );

  @override
  void initState() {
    super.initState();
    // Check for phone call support.
    // canLaunchUrl(httpsUri).then((bool result) {
    //   setState(() {
    //     _hasCallSupport = result;
    //   });
    // });
  }

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Center(
        child: Container(
          height: height * 0.4,
          width: width * 0.85,
          decoration: DefaultAppTheme().roudendBoxImageContainer(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(IconApp.alertIcon),
              SizedBox(
                height: height * 0.02,
              ),
              Text("Aplicação desatualizada",
                  style: DefaultAppTheme().redTextSizedStyle(20.0)),
              SizedBox(
                height: height * 0.01,
              ),
              Container(
                width: width * 0.8,
                child: Text(
                    "Este aplicativo está desatualizado, por favor actualize a sua aplicação contactando o administrador ou baixe a nova versão do aplicativo clicando no botão abaixo.",
                    style:
                        DefaultAppTheme().descriptionSizedTextStyleBlack(13.0),
                    textAlign: TextAlign.center),
              ),
              SizedBox(
                height: height * 0.01,
              ),
              SizedBox(
                width: width * 0.5,
                child: ElevatedButton.icon(
                  icon: const SizedBox.shrink(),
                  style: DefaultAppTheme().buttonCustomStyle(),
                  label: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                    child: loading
                        ? LoadingIndicator.simpleLoading()
                        : const Text(
                            "Actualizar",
                            style: TextStyle(color: Colors.white, fontSize: 15),
                          ),
                  ),
                  onPressed: () {
                    // _launchInBrowser(httpsUri);
                    // _launchInBrowser(httpsUri);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Future<void> _launchInBrowser(Uri url) async {
  //   print("Open url $url");
  //   if (!await launchUrl(
  //     url,
  //     mode: LaunchMode.inAppBrowserView,
  //   )) {
  //     throw Exception('Could not launch $url');
  //   }
  // }
}
