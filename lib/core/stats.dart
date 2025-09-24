import '../models/engine.dart';
import '../models/scenario.dart';
import 'timing.dart';

class BenchmarkStats {
  final int frames;
  final double avgBuildMs;
  final double avgRasterMs;
  final double p95FrameMs;
  final double p99FrameMs;
  final double jankPercent; // threshold 초과 비율
  final double thresholdMs;

  BenchmarkStats({
    required this.frames,
    required this.avgBuildMs,
    required this.avgRasterMs,
    required this.p95FrameMs,
    required this.p99FrameMs,
    required this.jankPercent,
    required this.thresholdMs,
  });

  Map<String, dynamic> toMap({
    required Engine engine,
    required Scenario scenario,
    required double itemW,
    required double itemH,
    required int warmupSec,
    required int measureSec,
    required double refreshRate,
  }) {
    return {
      'engine': engine.name,
      'scenario': scenario.label,
      'item_w': itemW,
      'item_h': itemH,
      'warmup_s': warmupSec,
      'measure_s': measureSec,
      'refresh_hz': refreshRate,
      'threshold_ms': thresholdMs,
      'frames': frames,
      'avg_build_ms': avgBuildMs,
      'avg_raster_ms': avgRasterMs,
      'p95_frame_ms': p95FrameMs,
      'p99_frame_ms': p99FrameMs,
      'jank_%': jankPercent,
      'timestamp': DateTime.now().toIso8601String(),
    };
  }
}

double _percentile(List<double> sorted, double p) {
  if (sorted.isEmpty) return 0;
  final rank = p * (sorted.length - 1);
  final low = rank.floor();
  final high = rank.ceil();
  if (low == high) return sorted[low];
  final w = rank - low;
  return sorted[low] * (1 - w) + sorted[high] * w;
}

BenchmarkStats summarize(List<TimingSample> samples, double thresholdMs) {
  if (samples.isEmpty) {
    return BenchmarkStats(
      frames: 0,
      avgBuildMs: 0,
      avgRasterMs: 0,
      p95FrameMs: 0,
      p99FrameMs: 0,
      jankPercent: 0,
      thresholdMs: thresholdMs,
    );
  }
  final builds = samples.map((e) => e.buildMs).toList()..sort();
  final rasters = samples.map((e) => e.rasterMs).toList()..sort();
  final frames = <double>[for (final s in samples) s.buildMs + s.rasterMs]
    ..sort();

  final jankCount = frames.where((v) => v > thresholdMs).length;
  final jankPercent = 100.0 * jankCount / frames.length;

  final avgBuild = builds.reduce((a, b) => a + b) / builds.length;
  final avgRaster = rasters.reduce((a, b) => a + b) / rasters.length;

  return BenchmarkStats(
    frames: frames.length,
    avgBuildMs: avgBuild,
    avgRasterMs: avgRaster,
    p95FrameMs: _percentile(frames, 0.95),
    p99FrameMs: _percentile(frames, 0.99),
    jankPercent: jankPercent,
    thresholdMs: thresholdMs,
  );
}
