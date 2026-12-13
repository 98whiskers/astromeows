import 'package:flutter/material.dart';

class GameInfo extends StatelessWidget {
  final int round;
  final int fuel;
  final int research;
  final int position;
  final int goal;

  const GameInfo({super.key, required this.round, required this.fuel, required this.goal, required this.position, required this.research});

  @override
  Widget build(BuildContext context) {
        return Wrap(
        spacing: 16,
        runSpacing: 8,
        children: [
            Text("Round: $round"),
            Text("Fuel: $fuel"),
            Text("Research: $research"),
            Text("Position: $position / $goal"),
        ],
    );
  }
}