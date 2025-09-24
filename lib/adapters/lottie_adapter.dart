import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'adapter.dart';

class LottieFlutterAdapter extends LottiePlayerAdapter {
  const LottieFlutterAdapter();

  @override
  Widget buildPlayer({
    required String sourceUrl,
    required Size size,
    required bool repeat,
  }) {
    return SizedBox(
      child: Lottie.network(
        sourceUrl,
        repeat: repeat,
        width: size.width,
        height: size.height,
      ),
    );
  }
}
