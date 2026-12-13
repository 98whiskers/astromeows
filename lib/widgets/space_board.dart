// playing board
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'space_board_layout.dart';

class SpaceBoard extends StatelessWidget {
  final int goal;
  final int position;

  final List<int> reachableFields;
  final int? selectedLanding;
  final ValueChanged<int> onFieldSelected;

  const SpaceBoard({super.key, required this.goal, required this.position, required this.reachableFields, required this.selectedLanding, required this.onFieldSelected});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size size = Size(constraints.maxWidth, constraints.maxHeight);
        if (!size.width.isFinite || !size.height.isFinite || size.width <= SpaceBoardLayout.PADDING * 2 || size.height <= SpaceBoardLayout.PADDING * 2) { return const SizedBox.shrink(); }

        final layout = SpaceBoardLayout(size: size, goal: goal);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            final int? field = layout.hitTest(details.localPosition, reachableFields);

            if (field != null) { onFieldSelected(field); }
          },

          child: CustomPaint(size:size, painter: SpaceBoardPainter(layout: layout, goal: goal, position: position, reachableFields: reachableFields, selectedLanding: selectedLanding),)
        );
      }
    );
  }
}

class SpaceBoardPainter extends CustomPainter {
  final SpaceBoardLayout layout;
  final int goal;
  final int position;
  final List<int> reachableFields;
  final int? selectedLanding;

  SpaceBoardPainter({required this.layout, required this.goal, required this.position, required this.reachableFields, required this.selectedLanding});

  @override
  void paint(Canvas canvas, Size size) {
    final fieldPositions = layout.fieldPositions;
    final fieldRadius = layout.fieldRadius;

    // connections between the fields
    final Paint pathPaint = Paint()..color = Colors.blueGrey..strokeWidth = 1.5..style = PaintingStyle.stroke..isAntiAlias = true;
    final Path path = Path()..moveTo(fieldPositions.first.dx, fieldPositions.first.dy);
    for (final field in fieldPositions.skip(1)) { path.lineTo(field.dx, field.dy); }
    canvas.drawPath(path, pathPaint);

    final Paint normalPaint = Paint()..color = Colors.grey;
    final Paint startPaint = Paint()..color = Colors.yellow;
    final Paint goalPaint = Paint()..color = Colors.deepOrange;
    final Paint visitedPaint = Paint()..color = Colors.blueGrey;
    final Paint playerPaint = Paint()..color = Colors.blue;
    final Paint reachablePaint = Paint()..color = Colors.indigo;
    final Paint selectedPaint = Paint()..color = Colors.cyanAccent;

    // draw all fields
    for (int i = 0; i < fieldPositions.length; i++) {
      final Paint fieldPaint;

      // normal fields
      if (i == 0) { fieldPaint = startPaint; }
      else if (i == goal) { fieldPaint = goalPaint; }
      else if (i < position) { fieldPaint = visitedPaint; }
      else { fieldPaint = normalPaint; }
      canvas.drawCircle(fieldPositions[i], fieldRadius, fieldPaint);

      // highlight all reachable fields
      for (final field in reachableFields) {
        canvas.drawCircle(layout.positionOf(field), fieldRadius * 1.5, reachablePaint);
      }

      // highlight currently selected landing field
      final int? landing = selectedLanding;
      if (landing != null && reachableFields.contains(landing)) {
        canvas.drawCircle(layout.positionOf(landing), fieldRadius * 1.5, selectedPaint);
        canvas.drawCircle(layout.positionOf(landing), fieldRadius * 2, Paint()..color = Colors.cyanAccent..strokeWidth = 2..style = PaintingStyle.stroke);
      }

      // current player position
      if(position >= 0 && position < fieldPositions.length) { canvas.drawCircle(fieldPositions[position], fieldRadius * 1.5, playerPaint); }
    }
  }

  @override
  bool shouldRepaint(covariant SpaceBoardPainter oldDelegate) {
    return oldDelegate.layout.goal != layout.goal || oldDelegate.layout.size != layout.size || oldDelegate.position != position || oldDelegate.selectedLanding != selectedLanding || !listEquals(oldDelegate.reachableFields, reachableFields);
  }
}