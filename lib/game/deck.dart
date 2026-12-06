import 'dart:math';

enum DeckKind {
  navigator(1, 4),
  engineer(5, 10);

  final int minValue;
  final int maxValue;

  const DeckKind(this.minValue, this.maxValue);
}

class Deck {
  // cpnstants
  static const int COPIES_PER_CARD = 4;

  // 
  final DeckKind kind;
  final Random _random;

  final List<int> _cards = [];

  // constructor
  Deck({required this.kind, Random? random,}) : _random = random ?? Random() { _refill(); }

  int get remaining => _cards.length;
  bool get isEmpty => _cards.isEmpty;

  // create new deck when empty or on initialization
  void _refill(){
    _cards.clear();

    for (
      int value = kind.minValue;
      value <= kind.maxValue;
      value++
    ) {
      for (
        int copy = 0;
        copy < COPIES_PER_CARD;
        copy++
      ) {
        _cards.add(value);
      }

      _cards.shuffle(_random);
    }
  }

  int draw() {
    if (isEmpty) { _refill(); }
    return _cards.removeLast();
  }

  void reset() { _refill(); }
}