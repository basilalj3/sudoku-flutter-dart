import 'dart:convert';

import 'board.dart';

enum Difficulty { easy, medium, hard, expert }

class Puzzle {
  final String id;
  final Difficulty difficulty;
  final String givens;

  const Puzzle(this.id, this.difficulty, this.givens);

  /// Dart 3 pattern matching checks the JSON shape and field types at once.
  factory Puzzle.fromJson(Object? json) => switch (json) {
    {'id': String id, 'difficulty': String d, 'givens': String givens} =>
      Puzzle(id, Difficulty.values.byName(d), givens),
    _ => throw FormatException('Invalid puzzle entry: $json'),
  };

  Board toBoard() => Board.fromString(givens);
}

/// Parses `{"puzzles": [ {...}, ... ]}`.
List<Puzzle> parsePuzzles(String jsonText) {
  if (jsonDecode(jsonText) case {'puzzles': List<Object?> entries}) {
    return [for (final e in entries) Puzzle.fromJson(e)];
  }
  throw const FormatException('Expected an object with a "puzzles" list');
}
