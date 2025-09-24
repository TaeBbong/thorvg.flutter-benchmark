import 'dart:ui';
import 'package:flutter/widgets.dart';

abstract class LottiePlayerAdapter {
  const LottiePlayerAdapter();

  Widget buildPlayer({
    required String sourceUrl,
    required Size size,
    required bool repeat,
  });
}
