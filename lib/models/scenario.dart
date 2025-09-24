import 'dart:math' as math;

enum Scenario { single, grid2x2, grid3x3, listScroll }

extension ScenarioX on Scenario {
  String get label {
    switch (this) {
      case Scenario.single:
        return 'Single';
      case Scenario.grid2x2:
        return 'Grid 2x2';
      case Scenario.grid3x3:
        return 'Grid 3x3';
      case Scenario.listScroll:
        return 'List Scroll';
    }
  }

  int gridCount() {
    switch (this) {
      case Scenario.single:
        return 1;
      case Scenario.grid2x2:
        return 4;
      case Scenario.grid3x3:
        return 9;
      case Scenario.listScroll:
        return 0;
    }
  }

  int gridSide() {
    final count = gridCount();
    return count == 0 ? 0 : math.sqrt(count).round();
  }
}
