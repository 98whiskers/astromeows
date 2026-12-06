// ignore_for_file: constant_identifier_names, non_constant_identifier_names

import 'package:flutter/material.dart';
import 'dart:math';

enum GameStatus {
  ongoing,
  won,
  lost,
}

enum DeckKind {
  navigator(1, 4),
  engineer(5, 10);

  final int minValue;
  final int maxValue;

  const DeckKind(this.minValue, this.maxValue);
}

void main() {
  runApp(const AstroMeows());
}

class AstroMeows extends StatelessWidget {
  const AstroMeows({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  static const int BASE_VALUE = 5; // default start face value
  static const int MAX_CREW_VALUE = 21; // turn loss condition
  static const int COPIES_PER_CARD = 4;

  final List<int> _crew = [5];
  final List<int> _navigatorDeck = []; // card values 1-4
  final List <int> _engineerDeck = []; // card values 5-10

  int fuel = 6; // moves per round
  int position = 0;
  int round = 1;
  int research = 0; // visited points of interest
  int goal = 30;

  int get crewValue => _crew.fold(0, (sum, card) => sum + card); // combined face values of all recruited crew members

  String message = "Recruit a crew!"; // comment/info on whatever is currently happening

  int bursts = 0; // track how many times player went over creew limits for bonus challenges

  GameStatus get gameStatus {
    if (position >= goal) { return GameStatus.won; }
    if (fuel <= 0) { return GameStatus.lost; }
    return GameStatus.ongoing;
  }

  bool get isGameOver => gameStatus != GameStatus.ongoing;
  bool get isOverloaded => crewValue > MAX_CREW_VALUE;
  bool get canRecruit => !isGameOver && crewValue < MAX_CREW_VALUE;
  bool get canFly => !isGameOver && !isOverloaded && _crew.isNotEmpty;
  
  @override
  void initState() {
    super.initState(); 
    // create initial card decks on lifecycle start
    _navigatorDeck.addAll(_createDeck(DeckKind.navigator));
    _engineerDeck.addAll(_createDeck(DeckKind.engineer));
  }

  // create deck with defined copies of each face value and shuffle 
  List<int> _createDeck(DeckKind kind) {
    final List<int> deck = [
      for (int value = kind.minValue; value <= kind.maxValue; value++)
        for (int copy = 0; copy < COPIES_PER_CARD; copy++)
          value,
    ];

    deck.shuffle(_random);
    
    return deck;
  }

  // get current version of a specific deck
  List<int> _getDeck(DeckKind kind) {
    return switch (kind) {
      DeckKind.navigator => _navigatorDeck,
      DeckKind.engineer => _engineerDeck,
    };
  }

  // draw card from specific deck or refill if empty
  int _drawCard(DeckKind kind) {
    final List<int> deck = _getDeck(kind);

    if (deck.isEmpty) {
      deck.addAll(_createDeck(kind));
    }

    return deck.removeLast();
  }

  void _recruit(DeckKind kind){
    if (!canRecruit) return;

    setState(() {
      final int card = _drawCard(kind);
      _crew.add(card);

      if (isOverloaded) {
        fuel--;
        bursts++;
        message = "Overload! Fuel lost.";
        _nextRound();
      } else {
        message = "Recruited crew member: $card";
      }
    });
  }

  void _fly() {
    if (!canFly) return;

    setState(() {
      final int previousPosition = position;

      position = min<int>(goal, position + crewValue);
      fuel--;

      final int distance = position - previousPosition;
      message = "Travelled $distance fields.";

      _nextRound();
    });
  }

  // return to initial crew state for debug or new round
  void _resetCrew() {
    setState(() {
      _crew.clear();
      _crew.add(BASE_VALUE);
    });
  }

  void _resetGame() {
    setState(() {
      fuel = 6;
      position = 0;
      round = 1;
      research = 0;
      bursts = 0;
      message = "Recruit a crew!";
      
      _crew.clear();
      _crew.add(BASE_VALUE);

      _navigatorDeck.clear();
      _navigatorDeck.addAll(_createDeck(DeckKind.navigator));
      _engineerDeck.clear();
      _engineerDeck.addAll(_createDeck(DeckKind.engineer));
    });
  }

  // start every new turn with a random engineer card and clear previous crew
  void _nextRound() {
    if (isGameOver) return;

    round++;

    _crew.clear();
    _crew.add(_drawCard(DeckKind.engineer));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Round: $round"),
            Text("Fuel: $fuel"),
            Text("Research: $research"),
            Text("Position: $position / $goal"),

            const SizedBox(height: 24),
            Text("Crew: $crewValue / $MAX_CREW_VALUE"),

            // temp crew card visualization
            // TODO: replace with actual card assets
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final card in _crew)
                  Card(
                    child: Padding(padding: const EdgeInsets.all(16),
                    child: Text("$card"),
                    )
                  )
              ],
            ),

            const SizedBox(height: 16),
            Text("Navigators: ${_navigatorDeck.length} cards"),
            ElevatedButton(
              onPressed: canRecruit ? () => _recruit(DeckKind.navigator) : null,
              child: const Text("Recruit Navigator (1-4)")
            ),

            const SizedBox(height: 16),
            Text("Engineers: ${_engineerDeck.length} cards"),
            ElevatedButton(
              onPressed: canRecruit ? () => _recruit(DeckKind.engineer) : null,
              child: const Text("Recruit Engineer (5-10)")
            ),

            const SizedBox(height: 16),
            FilledButton(
              onPressed: canFly ? _fly : null,
               child: Text("Fly $crewValue fields")
              ),

              const SizedBox(height: 16),
              Text(message),

              if (!isGameOver) OutlinedButton(onPressed: _resetGame, child: const Text("Reset Game")),
              if (isGameOver) ...[
                const SizedBox(height: 24),

                Text(gameStatus == GameStatus.won ? "Mission Completed!" : "Mission failed..."),
                ElevatedButton(onPressed: _resetGame, child: const Text("Play Again")),
              ],
          ],
      ),)
    );
  }
}
