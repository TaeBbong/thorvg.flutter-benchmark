import 'package:flutter/material.dart';
import '../core/stats.dart';
import '../models/engine.dart';
import '../models/scenario.dart';

class Summary extends StatelessWidget {
  const Summary({
    super.key,
    required this.stats,
    required this.scenario,
    required this.engine,
    required this.thresholdMsText,
  });

  final BenchmarkStats stats;
  final Scenario scenario;
  final Engine engine;
  final String thresholdMsText;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Result — ${engine.name} / ${scenario.label}',
            style: text.titleMedium,
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _kv('Frames', '${stats.frames}'),
              _kv('Avg Build', '${stats.avgBuildMs.toStringAsFixed(2)} ms'),
              _kv('Avg Raster', '${stats.avgRasterMs.toStringAsFixed(2)} ms'),
              _kv('P95 Frame', '${stats.p95FrameMs.toStringAsFixed(2)} ms'),
              _kv('P99 Frame', '${stats.p99FrameMs.toStringAsFixed(2)} ms'),
              _kv(
                'Jank > $thresholdMsText',
                '${stats.jankPercent.toStringAsFixed(1)} %',
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Tip: Profile/Release 모드 + 60/120Hz 기기에서 각각 측정해 보세요.'),
        ],
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Chip(
      label: Text.rich(
        TextSpan(
          text: '$k: ',
          style: const TextStyle(fontWeight: FontWeight.w600),
          children: [
            TextSpan(
              text: v,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ],
        ),
      ),
    );
  }
}
