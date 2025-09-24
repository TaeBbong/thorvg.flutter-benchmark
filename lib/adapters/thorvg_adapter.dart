import 'package:flutter/material.dart';
import 'adapter.dart';
import 'package:thorvg/thorvg.dart' as Thorvg;

class ThorvgAdapter extends LottiePlayerAdapter {
  const ThorvgAdapter();

  @override
  Widget buildPlayer({
    required String sourceUrl,
    required Size size,
    required bool repeat,
  }) {
    return SizedBox(
      child: Thorvg.Lottie.network(
        sourceUrl,
        repeat: repeat,
        width: size.width,
        height: size.height,
      ),
    );
  }
}
