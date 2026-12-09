/// A 9x9 Sudoku board. 0 means an empty cell. Cells filled in the original
/// puzzle are "givens" and cannot be changed.
class Board {
  static const int size = 9;
  static const int cellCount = size * size;

  final List<int> _cells;
  final List<bool> _given;

  Board._(this._cells, this._given);

  /// Parses 81 characters; '0' or '.' is an empty cell.
  factory Board.fromString(String text) {
    if (text.length != cellCount) {
      throw FormatException('Expected $cellCount cells, found ${text.length}');
    }
    final cells = <int>[];
    for (final ch in text.split('')) {
      final value = ch == '.' ? 0 : int.tryParse(ch);
      if (value == null) throw FormatException('Invalid character "$ch"');
      cells.add(value);
    }
    return Board._(cells, [for (final v in cells) v != 0]);
  }

  int get(int row, int col) => _cells[_index(row, col)];

  bool isGiven(int row, int col) => _given[_index(row, col)];

  void set(int row, int col, int value) {
    RangeError.checkValueInInterval(value, 0, 9, 'value');
    final i = _index(row, col);
    if (_given[i]) {
      throw StateError('Cell ($row, $col) is a given and cannot be changed');
    }
    _cells[i] = value;
  }

  /// The list itself only checks 0..80, so (0, 10) would silently read cell
  /// (1, 1). Checking row and column separately catches that.
  static int _index(int row, int col) {
    RangeError.checkValueInInterval(row, 0, size - 1, 'row');
    RangeError.checkValueInInterval(col, 0, size - 1, 'col');
    return row * size + col;
  }

  /// Clears every value the player entered, keeping the givens.
  void reset() {
    for (var i = 0; i < cellCount; i++) {
      if (!_given[i]) _cells[i] = 0;
    }
  }

  /// Copies a solution into the non-given cells.
  void fillFrom(List<int> solution) {
    for (var i = 0; i < cellCount; i++) {
      if (!_given[i]) _cells[i] = solution[i];
    }
  }

  bool get isFull => !_cells.contains(0);

  /// A read-only copy of the 81 values, row by row.
  List<int> get cells => List.unmodifiable(_cells);
}
