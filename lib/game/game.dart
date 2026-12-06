// ignore_for_file: constant_identifier_names

import 'dart:math';
import 'deck.dart';
import 'level_data.dart';

enum GameStatus {
  ongoing,
  won,
  lost,
}

class Game {
  final LevelData level;

  // constants
  static const int BASE_VALUE = 5; // default start face value
  static const int MAX_CREW_VALUE = 21; // turn loss condition

  // card decks
  late final Deck _navigatorDeck;
  late final Deck _engineerDeck;
  final List<int> _crew = [BASE_VALUE];

  // game state
  int _fuel; // moves per round
  int _position = 0;
  int _round = 1;
  int _research = 0; // visited points of interest
  int _busts = 0;
  String _message = "Recruit a crew!"; // comment/info on whatever is currently happening

  // constructor
  Game({
    required this.level, Random? random
  }) : _fuel = level.initialFuel {
    final Random rng = random ?? Random();

    _navigatorDeck = Deck(kind: DeckKind.navigator, random: rng);
    _engineerDeck = Deck(kind: DeckKind.engineer, random: rng);
  }

  int get fuel => _fuel;
  int get position => _position;
  int get round => _round;
  int get research => _research;
  int get busts => _busts;
  int get goal => level.fields;
  String get message => _message;
  List<int> get crew => List.unmodifiable(_crew);

  int get navigatorRemaining => _navigatorDeck.remaining;
  int get engineerRemaining => _engineerDeck.remaining;
  int get crewValue => _crew.fold(0, (sum, card) => sum + card);

  GameStatus get gameStatus {
    if (position >= goal) { return GameStatus.won; }
    if (fuel <= 0) { return GameStatus.lost; }
    return GameStatus.ongoing;
  }

  bool get isGameOver => gameStatus != GameStatus.ongoing;
  bool get isOverloaded => crewValue > MAX_CREW_VALUE;
  bool get canRecruit => !isGameOver && crewValue < MAX_CREW_VALUE;
  bool get canFly => !isGameOver && !isOverloaded && _crew.isNotEmpty;

  // helpers
  Deck _getDeck(DeckKind kind) {
    return switch (kind) {
      DeckKind.navigator => _navigatorDeck,
      DeckKind.engineer => _engineerDeck,
    };
  }

  // start every new turn with a random engineer card and clear previous crew
  void _nextRound() {
    if (isGameOver) return;

    _round++;

    _crew.clear();
    _crew.add(_engineerDeck.draw());
  }

  // player actions
  void recruit(DeckKind kind){
    if (!canRecruit) return;

    final int card = _getDeck(kind).draw();
      _crew.add(card);

      if (isOverloaded) {
        _fuel--;
        _busts++;
        _message = "Overload! Fuel lost.";
        _nextRound();
      } else {
        _message = "Recruited crew member: $card";
      }
  }

  void fly() {
    if (!canFly) return;

    final int previousPosition = position;

    _position = min<int>(goal, position + crewValue);
    _fuel--;

    final int distance = position - previousPosition;
    _message = "Travelled $distance fields.";

    _nextRound();
  }

  void reset() {
    _fuel = level.initialFuel;
    _position = 0;
    _round = 1;
    _research = 0;
    _busts = 0;
    _message = "Recruit a crew!";
    
    _crew.clear();
    _crew.add(BASE_VALUE);

    _navigatorDeck.reset();
    _engineerDeck.reset();
  }
}