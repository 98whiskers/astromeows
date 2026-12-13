import 'dart:math';
import 'dart:ui';

class SpaceBoardLayout {
  static const double PADDING = 16;

  final Size size;
  final int goal;

  late final int columns;
  late final int rows;
  late final double horizontalSpacing;
  late final double verticalSpacing;
  late final double fieldRadius;

  late final List<Offset> fieldPositions;

  SpaceBoardLayout({required this.size, required this.goal}) {
    final int fieldCount = goal + 1;
    columns = min<int>(fieldCount, max<int>(2, sqrt(fieldCount * size.width / size.height).ceil()));
    rows = (fieldCount / columns).ceil();
    horizontalSpacing = (size.width - PADDING * 2) / max<int>(1, columns - 1);
    verticalSpacing = (size.height - PADDING * 2) / max<int>(1, rows - 1);
    fieldRadius = min<double>(6.0, min(horizontalSpacing, verticalSpacing) * 0.24);
    fieldPositions = List.unmodifiable([
      for (int i = 0; i < fieldCount; i++)
      _calculatePosition(i)
    ]);
  }

  Offset _calculatePosition(int index) {
    final int row = index  ~/ columns;
    final int column = index % columns;
    final int visualColumn = row.isEven ? column : columns - 1 - column;

    final double dx = PADDING + visualColumn * horizontalSpacing;
    final double dy = PADDING + row * verticalSpacing;

    return Offset(dx, dy);
  }

  Offset positionOf(int field) { return fieldPositions[field]; }

  // which field is closest to whereever user clicked?
  int? hitTest(Offset localPosition, List<int> candidates) {
    final double hitRadius = min<double>(24, min(horizontalSpacing, verticalSpacing) * 0.5); // field by itself is too small to be hit accurately esp. on mobile 
    int ? nearestField;
    double nearestDistance = double.infinity;

    for (final int field in candidates) {
      final double distance = (positionOf(field) - localPosition).distance;

      if (distance <= hitRadius && distance < nearestDistance) {
        nearestDistance = distance;
        nearestField = field;
      }
    }

    return nearestField;
  }
}