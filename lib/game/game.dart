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
  static const int NAVIGATION_TOLERANCE = 2; // in what range player can chose a landing spot 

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

  int? _selectedLanding;

  // constructor
  Game({
    required this.level, Random? random
  }) : _fuel = level.initialFuel {
    final Random rng = random ?? Random();

    _navigatorDeck = Deck(kind: DeckKind.navigator, random: rng);
    _engineerDeck = Deck(kind: DeckKind.engineer, random: rng);
    _updateLandingSelection();
  }

  int get fuel => _fuel;
  int get position => _position;
  int get round => _round;
  int get research => _research;
  int get busts => _busts;
  int get goal => level.fields;
  String get message => _message;
  List<int> get crew => List.unmodifiable(_crew);

  int get navigationTolerance => NAVIGATION_TOLERANCE; // should be manipulatable(manipulable??) through items  
  int get minFlightDistance => max<int>(1, crewValue - navigationTolerance);
  int get maxFlightDistance => crewValue;
  List<int> get reachableFields {
    if (isGameOver || isOverloaded || _crew.isEmpty) { return const []; }
    final int firstField = min<int>(goal, _position + minFlightDistance);
    final int lastField = min<int>(goal, _position + maxFlightDistance);
    return [for (int field = firstField; field <= lastField; field++) field];
  }
  int? get selectedLanding => _selectedLanding;
  int get selectedFlightDistance {
    final int? landing = _selectedLanding;
    if (landing == null) return 0;
    return landing - _position;
  }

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
  bool get canFly => !isGameOver && !isOverloaded && _crew.isNotEmpty && _selectedLanding != null && reachableFields.contains(_selectedLanding);

  // helpers
  Deck _getDeck(DeckKind kind) {
    return switch (kind) {
      DeckKind.navigator => _navigatorDeck,
      DeckKind.engineer => _engineerDeck,
    };
  }

  void _updateLandingSelection() {
    final List<int> fields = reachableFields;
    if (fields.isEmpty) { _selectedLanding = null; return; }
    if (!fields.contains(_selectedLanding)) { _selectedLanding = fields.last; }
  }

  // start every new turn with a random engineer card and clear previous crew
  void _nextRound() {
    _selectedLanding = null;
    if (isGameOver) return;

    _round++;

    _crew.clear();
    _crew.add(_engineerDeck.draw());
    _updateLandingSelection();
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
        _updateLandingSelection();
      }
  }

  void fly() {
    final int? landing = _selectedLanding;
    if (landing == null || !canFly) return;

    final int previousPosition = position;

    _position = landing;
    _fuel--;

    final int distance = position - previousPosition;
    _message = "Travelled $distance fields.";

    _nextRound();
  }

  void selectLanding(int field) {
    if (!reachableFields.contains(field)) return;
    _selectedLanding = field;
  }

  void reset() {
    _fuel = level.initialFuel;
    _position = 0;
    _round = 1;
    _research = 0;
    _busts = 0;
    _message = "Recruit a crew!";
    _selectedLanding = null;
    
    _crew.clear();
    _crew.add(BASE_VALUE);

    _navigatorDeck.reset();
    _engineerDeck.reset();
    _updateLandingSelection();
  }
}