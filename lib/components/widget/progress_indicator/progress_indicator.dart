import 'package:chokwe_forms/components/styles/const_colors.dart';
import 'package:chokwe_forms/components/styles/default_app_theme.dart';
import 'package:chokwe_forms/components/widget/progress_indicator/radial_painter.dart';
import 'package:flutter/material.dart';

class CustomProgressIndicator {
  circular(controller, maxDuration, children) {
    return AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return Container(
            height: 100,
            width: 100,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                children,
                // Padding(
                //   padding: const EdgeInsets.all(5.0),
                //   child: CustomPaint(
                //     painter: LiquidPainter(
                //       _controller.value * maxDuration,
                //       maxDuration.toDouble(),
                //     ),
                //   ),
                // ),
                CustomPaint(
                    painter: RadialProgressPainter(
                  value: controller.value * maxDuration,
                  // backgroundGradientColors: gradientColors,
                  backgroundGradientColors: [
                    DefaultAppTheme.baseColor,
                    DefaultAppTheme.baseColor
                  ],
                  minValue: 0,
                  maxValue: maxDuration.toDouble(),
                )),
              ],
            ),
          );
        });
  }
}
