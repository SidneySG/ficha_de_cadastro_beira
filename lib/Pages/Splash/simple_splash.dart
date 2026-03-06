import 'dart:convert';

import 'package:chokwe_forms/Services/constants/application.dart';
import 'package:chokwe_forms/Services/requests/application.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/progress_indicator/progress_indicator.dart';
import 'package:flutter/material.dart';
import 'package:ionicons/ionicons.dart';

class DefaultSplashPage extends StatefulWidget {
  const DefaultSplashPage({super.key});

  @override
  State<DefaultSplashPage> createState() => _DefaultSplashPageState();
}

class _DefaultSplashPageState extends State<DefaultSplashPage>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late AnimationController _animationButtonController;
  bool isPlaying = false;
  bool applicationValid = false;
  bool loading = false;

  int maxDuration = 5;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
        vsync: this, duration: Duration(seconds: maxDuration))
      ..addListener(() {
        setState(() {});
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          isPlaying = false;
          print("Control end");
          validateRediration();
        }
      });
    _animationButtonController = AnimationController(
      vsync: this,
      //change the animation duration for a slower or faster animation.
      //For example, replacing 1000 with 5000 will give you a 5x slower animation.
      duration: Duration(milliseconds: 1000),
    );

    _controller.reset();
    _controller.forward();
    if (_controller.isCompleted) {
      _animationButtonController.forward();
    }
    verifyApplicationVersion();
  }

  @override
  void dispose() {
    _controller.dispose();
    _animationButtonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double xAxisValue = 0;
    double yAxisValue = 10;
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return Scaffold(
      backgroundColor: DefaultAppTheme.bgColorPages,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomProgressIndicator().circular(
            _controller,
            maxDuration,
            Center(
              child: Container(
                padding: EdgeInsets.all(5),
                child: Image.asset('lib/components/assets/logo/logonew.png',
                    height: 100),
                // child: Image.asset('lib/components/assets/logo/maxixe_logo.png',
                //     height: 60),
              ),
            ),
          ),
          SizedBox(
            height: height * 0.02,
          ),
          Center(
            child: Text(
              "Por uma governação autárquica transparente,",
              style: DefaultAppTheme().titleTextStyle(),
            ),
          ),
          Center(
            child: Text(
              "participativa e inclusiva",
              style: DefaultAppTheme().titleTextStyle(),
            ),
          ),
          SizedBox(
            height: height * 0.008,
          ),
        ],
      ),
    );
  }

  verifyApplicationVersion() async {
    setState(() {
      loading = true;
    });
    var formData = <String, dynamic>{};
    formData['mobile_version'] = ApplicationConstants.appVersion;
    var resp = await ApplicationRequests().getAppVersion(formData);
    var jsonResp = jsonDecode(resp);
    if (jsonResp['valid']) {
      setState(() {
        applicationValid = true;
        loading = false;
      });
    }
    setState(() {
      loading = false;
    });
  }

  validateRediration() {
    if (loading) {
      _controller.reset();
      _controller.forward();
    } else {
      if (applicationValid) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (route) => false);
      } else {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/outdate_page', (route) => false);
      }
    }
  }
}
