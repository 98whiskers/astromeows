import 'package:flutter/material.dart';

class CrewCard extends StatelessWidget {
  final int value;
  const CrewCard({super.key, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(child: Padding(padding: const EdgeInsets.all(12), child: Text("$value")));
  }
}