import 'package:flutter/material.dart';
import '../game/game.dart';
import '../game/deck.dart';
import '../game/level_data.dart';

class GameScreen extends StatefulWidget {
  final LevelData level;

  const GameScreen({
    super.key,
    required this.level,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {

  late final Game _game;
  @override
  void initState() {
    super.initState();

    _game = Game(level: widget.level);
  }

  // callbacks
  void _recruit(DeckKind kind) {
    setState(() {
      _game.recruit(kind);
    });
  }

  void _fly() {
    setState(() {
      _game.fly();
    });
  }

  void _reset() {
    setState(() {
      _game.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Level ${_game.level.id}: ${_game.level.name}"),
            const SizedBox(height: 16),

            Text("Round: ${_game.round}"),
            Text("Fuel: ${_game.fuel}"),
            Text("Research: ${_game.research}"),
            Text("Position: ${_game.position} / ${_game.goal}"),

            const SizedBox(height: 24),
            Text("Crew: ${_game.crewValue} / ${Game.MAX_CREW_VALUE}"),

            // temp crew card visualization
            // TODO: replace with actual card assets
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final card in _game.crew)
                  Card(
                    child: Padding(padding: const EdgeInsets.all(16),
                    child: Text("$card"),
                    )
                  )
              ],
            ),

            const SizedBox(height: 16),
            Text("Navigators: ${_game.navigatorRemaining} cards"),
            ElevatedButton(
              onPressed: _game.canRecruit ? () => _recruit(DeckKind.navigator) : null,
              child: const Text("Recruit Navigator (1-4)")
            ),

            const SizedBox(height: 16),
            Text("Engineers: ${_game.engineerRemaining} cards"),
            ElevatedButton(
              onPressed: _game.canRecruit ? () => _recruit(DeckKind.engineer) : null,
              child: const Text("Recruit Engineer (5-10)")
            ),

            const SizedBox(height: 16),
            FilledButton(
              onPressed: _game.canFly ? _fly : null,
               child: Text("Fly ${_game.crewValue} fields")
              ),

              const SizedBox(height: 16),
              Text(_game.message),

              if (!_game.isGameOver) OutlinedButton(onPressed: _reset, child: const Text("Reset Game")),
              if (_game.isGameOver) ...[
                const SizedBox(height: 24),

                Text(_game.gameStatus == GameStatus.won ? "Mission Completed!" : "Mission failed..."),
                ElevatedButton(onPressed: _reset, child: const Text("Play Again")),
              ],
          ],
      ),)
    );
  }
}