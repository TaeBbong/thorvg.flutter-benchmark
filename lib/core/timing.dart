import 'dart:ui';
import 'package:flutter/scheduler.dart';

class TimingSample {
  final double buildMs;
  final double rasterMs;
  TimingSample(this.buildMs, this.rasterMs);
}

class FrameTimingCollector {
  final _samples = <TimingSample>[];
  bool _enabled = false;
  VoidCallback? _detach;

  void start() {
    if (_enabled) return;
    _enabled = true;
    _detach = _attach();
  }

  void stop() {
    _enabled = false;
    _detach?.call();
    _detach = null;
  }

  VoidCallback _attach() {
    void callback(List<FrameTiming> timings) {
      if (!_enabled) return;
      for (final t in timings) {
        final build = t.buildDuration.inMicroseconds / 1000.0;
        final raster = t.rasterDuration.inMicroseconds / 1000.0;
        _samples.add(TimingSample(build, raster));
      }
    }

    SchedulerBinding.instance.addTimingsCallback(callback);
    return () => SchedulerBinding.instance.removeTimingsCallback(callback);
  }

  List<TimingSample> drain() {
    final copy = List<TimingSample>.from(_samples);
    _samples.clear();
    return copy;
  }
}
