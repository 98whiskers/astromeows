import 'package:flutter/material.dart';

import '../game/game.dart';
import '../game/deck.dart';
import '../game/level_data.dart';

import '../widgets/space_board.dart';
import '../widgets/crew_card.dart';
import '../widgets/crew_panel.dart';
import '../widgets/game_info.dart';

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
    setState(() => _game.recruit(kind));
  }

  void _fly() { setState(_game.fly); }
  void _reset() { setState(_game.reset); }
  void _selectLanding(int field) { setState(() => _game.selectLanding(field)); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_game.level.name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GameInfo(round: _game.round, fuel: _game.fuel, goal: _game.goal, position: _game.position, research: _game.research),
                    const SizedBox(height: 16),
                    Expanded(child: SpaceBoard(goal: _game.goal, position: _game.position, reachableFields: _game.reachableFields, selectedLanding: _game.selectedLanding, onFieldSelected: _selectLanding,))
                  ],
                )
              ),
              const SizedBox(width: 16),
              const VerticalDivider(),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: 
                  CrewPanel(
                    crew: _game.crew,
                    crewValue: _game.crewValue,
                    maxCrewValue: Game.MAX_CREW_VALUE,
                    navigatorRemaining: _game.navigatorRemaining,
                    engineerRemaining: _game.engineerRemaining,
                    canRecruit: _game.canRecruit,
                    canFly: _game.canFly,
                    message: _game.message,
                    gameStatus: _game.gameStatus,
                    reachableFields: _game.reachableFields,
                    selectedLanding: _game.selectedLanding,
                    selectedFlightDistance: _game.selectedFlightDistance,

                    onRecruit: _recruit,
                    onFly: _fly,
                    onReset: _reset,
                    onLandingSelected: _selectLanding,
                  ),
              )
            ],
          )
        ),
      )
    );
  }
}