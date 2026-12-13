// playing board
import 'dart:math';
import 'package:flutter/material.dart';

class SpaceBoard extends StatelessWidget {
  final int goal;
  final int position;

  const SpaceBoard({super.key, required this.goal, required this.position});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(300, 180),
      painter: SpaceBoardPainter(goal: goal, position: position),
      child: const SizedBox.expand(),
    );
  }
}

class SpaceBoardPainter extends CustomPainter {
  final int goal;
  final int position;

  SpaceBoardPainter({required this.goal, required this.position});

  Offset _getFieldPosition(int index, int columns, double horizontalSpacing, double verticalSpacing, double padding) {
    final int row = index  ~/ columns;
    final int column = index % columns;
    final int visualColumn = row.isEven ? column : columns - 1 - column;

    final double dx = padding + visualColumn * horizontalSpacing;
    final double dy = padding + row * verticalSpacing;

    return Offset(dx, dy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const double padding = 16;

    if (size.width <= padding * 2 || size.height <= padding * 2) { return; }

    final int fieldCount = goal + 1;
    final int columns = min<int>(fieldCount, max<int>(2, sqrt(fieldCount * size.width / size.height).ceil()));
    final int rows = (fieldCount / columns).ceil();
    final double horizontalSpacing = (size.width - padding * 2) / max<int>(1, columns - 1);
    final double verticalSpacing = (size.height - padding * 2) / max<int>(1, rows - 1);
    final double fieldRadius = min<double>(6.0, min(horizontalSpacing, verticalSpacing) * 0.24);

    final List<Offset> fieldPositions = [
      for (int i = 0; i < fieldCount; i++) 
        _getFieldPosition(i, columns, horizontalSpacing, verticalSpacing, padding)
    ];

    // connections between the fields
    final Paint pathPaint = Paint()..color = Colors.blueGrey..strokeWidth = 1.5..style = PaintingStyle.stroke..isAntiAlias = true;
    final Path path = Path()..moveTo(fieldPositions.first.dx, fieldPositions.first.dy);
    for (final field in fieldPositions.skip(1)) { path.lineTo(field.dx, field.dy); }
    canvas.drawPath(path, pathPaint);

    final Paint normalPaint = Paint()..color = Colors.blueGrey;
    final Paint startPaint = Paint()..color = Colors.yellow;
    final Paint goalPaint = Paint()..color = Colors.deepOrange;
    final Paint visitedPaint = Paint()..color = Colors.grey;
    final Paint playerPaint = Paint()..color = Colors.blue;

    // draw all fields
    for (int i = 0; i < fieldCount; i++) {
      final Paint fieldPaint;

      // normal fields
      if (i == 0) { fieldPaint = startPaint; }
      else if (i == goal) { fieldPaint = goalPaint; }
      else if (i < position) { fieldPaint = visitedPaint; }
      else { fieldPaint = normalPaint; }
      canvas.drawCircle(fieldPositions[i], fieldRadius, fieldPaint);

      // current player position
      if(position >= 0 && position < fieldCount) { canvas.drawCircle(fieldPositions[position], fieldRadius * 1.5, playerPaint); }
    }
  }

  @override
  bool shouldRepaint(covariant SpaceBoardPainter oldDelegate) { return oldDelegate.goal != goal || oldDelegate.position != position; }
}