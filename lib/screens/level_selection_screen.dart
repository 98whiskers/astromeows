import 'package:flutter/material.dart';
import '../game/levels.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select level"),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (final level in levels)
            Card(
              child: ListTile(
                title: Text(level.name),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => GameScreen(level: level)
                  ));
                },
              ),
            ),
          ],
        )
      ),
    );
  }
}