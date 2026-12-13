
import 'package:flutter/material.dart';
import '../game/deck.dart';
import '../game/game.dart';
import 'crew_card.dart';

class CrewPanel extends StatelessWidget {
  final List<int> crew;
  final int crewValue;
  final int maxCrewValue;
  final int navigatorRemaining;
  final int engineerRemaining;
  final bool canRecruit;
  final bool canFly;
  final String message;
  final GameStatus gameStatus;
  final List<int> reachableFields;
  final int? selectedLanding;
  final int selectedFlightDistance;

  // Callbacks
  final ValueChanged<DeckKind> onRecruit;
  final VoidCallback onFly;
  final VoidCallback onReset;
  final ValueChanged<int> onLandingSelected;

  const CrewPanel({
    super.key,
    required this.crew,
    required this.crewValue,
    required this.maxCrewValue,
    required this.navigatorRemaining,
    required this.engineerRemaining,
    required this.canRecruit,
    required this.canFly,
    required this.message,
    required this.gameStatus,
    required this.onRecruit,
    required this.onFly,
    required this.onReset,
    required this.reachableFields,
    required this.selectedLanding,
    required this.selectedFlightDistance,
    required this.onLandingSelected,
  });

  bool get isGameOver => gameStatus != GameStatus.ongoing;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Text("Crew: $crewValue / ${Game.MAX_CREW_VALUE}"),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final card in crew)
                Card(
                  child: Padding(padding: const EdgeInsets.all(12),
                  child: Text("$card"),
                  )
                )
              ],
            ),

            // navigator recruitment
            const SizedBox(height: 16),
            Text("Navigators: $navigatorRemaining cards"),
            ElevatedButton(
              onPressed: canRecruit ? () => onRecruit(DeckKind.navigator) : null,
              child: const Text("Recruit Navigator (1-4)")
            ),

            // engineer recruitment
            const SizedBox(height: 16),
            Text("Engineers: $engineerRemaining cards"),
            ElevatedButton(
              onPressed: canRecruit ? () => onRecruit(DeckKind.engineer) : null,
              child: const Text("Recruit Engineer (5-10)")
            ),

            if (!isGameOver) ...[
              const SizedBox(height: 16),
              const Text("Select field to land on"),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final field in reachableFields)
                  ChoiceChip(label: Text("$field"), selected: selectedLanding == field, onSelected: (selected) { onLandingSelected(field); },)
                ],
              )
            ],
            // turn player options
            const SizedBox(height: 16),
            FilledButton(
              onPressed: canFly ? onFly : null,
               child: Text("Fly $selectedFlightDistance fields")
            ),

            const SizedBox(height: 16),
            Text(message),

            if (!isGameOver) OutlinedButton(onPressed: onReset, child: const Text("Reset Game")),
            if (isGameOver) ...[
              const SizedBox(height: 24),

              Text(gameStatus == GameStatus.won ? "Mission Completed!" : "Mission failed..."),
              ElevatedButton(onPressed: onReset, child: const Text("Play Again")),
            ],

          ],
        )
    );
  }
}
