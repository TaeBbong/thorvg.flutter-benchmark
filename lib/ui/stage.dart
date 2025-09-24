import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import '../adapters/adapter.dart';
import '../core/config.dart';
import '../models/scenario.dart';

class Stage extends StatelessWidget {
  final LottiePlayerAdapter adapter;
  final Scenario scenario;
  final Size itemSize;
  final String sourceUrl;

  const Stage({
    super.key,
    required this.adapter,
    required this.scenario,
    required this.itemSize,
    required this.sourceUrl,
  });

  @override
  Widget build(BuildContext context) {
    switch (scenario) {
      case Scenario.single:
        return Center(child: _tile(adapter, sourceUrl, itemSize));
      case Scenario.grid2x2:
      case Scenario.grid3x3:
        final side = scenario.gridSide();
        return Center(
          child: SizedBox(
            width: side * itemSize.width,
            height: side * itemSize.height,
            child: GridView.count(
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: side,
              children: List.generate(
                side * side,
                (_) => _tile(adapter, sourceUrl, itemSize),
              ),
            ),
          ),
        );
      case Scenario.listScroll:
        return ListView.builder(
          itemCount: kListItemCount,
          itemBuilder: (context, i) {
            return ListTile(
              title: Text('Item #$i'),
              trailing: _tile(adapter, sourceUrl, const Size(120, 120)),
            );
          },
        );
    }
  }

  Widget _tile(LottiePlayerAdapter adapter, String url, Size size) {
    return RepaintBoundary(
      child: adapter.buildPlayer(sourceUrl: url, size: size, repeat: true),
    );
  }
}
