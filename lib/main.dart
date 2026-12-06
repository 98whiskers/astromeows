// ignore_for_file: constant_identifier_names, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'screens/level_selection_screen.dart';

void main() {
  runApp(const AstroMeows());
}

class AstroMeows extends StatelessWidget {
  const AstroMeows({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LevelSelectionScreen()
    );
  }
}