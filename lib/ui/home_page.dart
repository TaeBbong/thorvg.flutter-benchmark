import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../adapters/adapter.dart';
import '../adapters/lottie_adapter.dart';
import '../adapters/thorvg_adapter.dart';
import '../core/config.dart';
import '../core/stats.dart';
import '../core/timing.dart';
import '../models/engine.dart';
import '../models/scenario.dart';
import 'stage.dart';
import 'summary.dart';

class BenchHome extends StatefulWidget {
  const BenchHome({super.key});

  @override
  State<BenchHome> createState() => _BenchHomeState();
}

class _BenchHomeState extends State<BenchHome> {
  Engine _engine = Engine.lottieFlutter;
  Scenario _scenario = Scenario.single;
  Size _itemSize = kDefaultItemSize;

  int _warmupSec = kDefaultWarmupSec;
  int _measureSec = kDefaultMeasureSec;

  bool _running = false;
  BenchmarkStats? _lastStats;
  final _collector = FrameTimingCollector();

  double get _refreshRate {
    try {
      final views = PlatformDispatcher.instance.views;
      if (views.isNotEmpty) {
        final d = views.first.display;
        if (d.refreshRate > 0) return d.refreshRate;
      }
    } catch (_) {}
    return 60.0;
  }

  double get _thresholdMs => 1000.0 / _refreshRate;

  Color get _engineColor =>
      _engine == Engine.lottieFlutter ? Colors.blue : Colors.orange;

  LottiePlayerAdapter get _adapter =>
      _engine == Engine.lottieFlutter
          ? const LottieFlutterAdapter()
          : const ThorvgAdapter();

  Future<void> _runBenchmark() async {
    if (_running) return;
    setState(() {
      _running = true;
      _lastStats = null;
    });

    _collector.start();

    try {
      await Future.delayed(Duration(seconds: _warmupSec));
      _collector.drain();

      await Future.delayed(Duration(seconds: _measureSec));
      final samples = _collector.drain();
      final stats = summarize(samples, _thresholdMs);

      if (!mounted) return;
      setState(() {
        _running = false;
        _lastStats = stats;
      });
    } finally {
      _collector.stop();
      if (!mounted) {
        _running = false;
        return;
      }
      if (_running) {
        setState(() => _running = false);
      }
    }
  }

  Future<void> _exportCsv() async {
    if (_lastStats == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/lottie_bench_${DateTime.now().millisecondsSinceEpoch}.csv',
    );

    final map = _lastStats!.toMap(
      engine: _engine,
      scenario: _scenario,
      itemW: _itemSize.width,
      itemH: _itemSize.height,
      warmupSec: _warmupSec,
      measureSec: _measureSec,
      refreshRate: _refreshRate,
    );

    final header = map.keys.join(',');
    final row = map.values
        .map((v) => v is String ? '"${v.replaceAll('"', '""')}"' : '$v')
        .join(',');

    await file.writeAsString('$header\n$row\n', mode: FileMode.writeOnly);

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('CSV exported: ${file.path}')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lottie A/B Benchmark'),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            onPressed: _lastStats == null ? null : _exportCsv,
            icon: const Icon(Icons.download),
          ),
        ],
      ),
      body: Column(
        children: [
          _controls(),
          const Divider(height: 1),
          Expanded(
            child: Stage(
              adapter: _adapter,
              scenario: _scenario,
              itemSize: _itemSize,
              sourceUrl: kLottieUrl,
            ),
          ),
          const Divider(height: 1),
          if (_lastStats != null)
            Summary(
              stats: _lastStats!,
              scenario: _scenario,
              engine: _engine,
              thresholdMsText: '${_thresholdMs.toStringAsFixed(2)}ms',
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _controls() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _buildEngineSelector(),
          _buildScenarioDropdown(),
          _buildItemSizeDropdown(),
          _buildTimingFields(),
          _buildRunButton(),
          _buildEngineChip(),
        ],
      ),
    );
  }

  Widget _buildEngineSelector() {
    return SegmentedButton<Engine>(
      showSelectedIcon: false,
      segments: const [
        ButtonSegment(value: Engine.lottieFlutter, label: Text('lottie')),
        ButtonSegment(value: Engine.thorvg, label: Text('thorvg')),
      ],
      selected: <Engine>{_engine},
      onSelectionChanged: (selection) => _updateEngine(selection.first),
    );
  }

  Widget _buildScenarioDropdown() {
    return DropdownButton<Scenario>(
      value: _scenario,
      items:
          Scenario.values
              .map(
                (scenario) => DropdownMenuItem(
                  value: scenario,
                  child: Text(scenario.label),
                ),
              )
              .toList(),
      onChanged: (value) {
        if (value != null) _updateScenario(value);
      },
    );
  }

  Widget _buildItemSizeDropdown() {
    return DropdownButton<Size>(
      value: _itemSize,
      items: const [
        DropdownMenuItem(value: Size(200, 200), child: Text('200x200')),
        DropdownMenuItem(value: Size(300, 300), child: Text('300x300')),
        DropdownMenuItem(value: Size(400, 400), child: Text('400x400')),
      ],
      onChanged: (value) {
        if (value != null) _updateItemSize(value);
      },
    );
  }

  Widget _buildTimingFields() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('Warm-up'),
        const SizedBox(width: 6),
        SizedBox(
          width: 64,
          child: TextFormField(
            initialValue: '$_warmupSec',
            keyboardType: TextInputType.number,
            onChanged: _onWarmupChanged,
          ),
        ),
        const SizedBox(width: 12),
        const Text('Measure'),
        const SizedBox(width: 6),
        SizedBox(
          width: 64,
          child: TextFormField(
            initialValue: '$_measureSec',
            keyboardType: TextInputType.number,
            onChanged: _onMeasureChanged,
          ),
        ),
        const SizedBox(width: 8),
        Text('Hz: ${_refreshRate.toStringAsFixed(0)} '),
      ],
    );
  }

  Widget _buildRunButton() {
    return FilledButton.icon(
      onPressed: _running ? null : _runBenchmark,
      icon: const Icon(Icons.play_arrow),
      label: Text(_running ? 'Running...' : 'Run (${_scenario.label})'),
    );
  }

  Widget _buildEngineChip() {
    return Chip(
      label: Text(_engine.name),
      backgroundColor: _engineColor.withAlpha(45),
      side: BorderSide(color: _engineColor),
    );
  }

  void _updateEngine(Engine engine) {
    setState(() => _engine = engine);
  }

  void _updateScenario(Scenario scenario) {
    setState(() => _scenario = scenario);
  }

  void _updateItemSize(Size size) {
    setState(() => _itemSize = size);
  }

  void _onWarmupChanged(String value) {
    final parsed = int.tryParse(value);
    if (parsed != null && parsed >= 0 && parsed <= 60) {
      _warmupSec = parsed;
    }
  }

  void _onMeasureChanged(String value) {
    final parsed = int.tryParse(value);
    if (parsed != null && parsed >= 1 && parsed <= 120) {
      _measureSec = parsed;
    }
  }
}
