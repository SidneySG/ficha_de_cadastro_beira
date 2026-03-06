import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ShimmerLoading {
  Shimmer formCardInfo(double height, double width) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        height: height * 0.05,
        // width: width * 0.02,
        decoration: DefaultAppTheme().loadingBgDescriptionContainerStyle(),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: height * 0.049,
                  width: width * 0.02,
                  decoration:
                      DefaultAppTheme().loadingDescriptionContainerStyle(),
                  // child: Text("Teste description"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
