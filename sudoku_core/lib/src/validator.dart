import 'board.dart';

/// A digit may appear only once in each row, column and 3x3 box.
abstract final class MoveValidator {
  /// True if [value] can go at ([row], [col]) without breaking a rule.
  static bool isValidMove(Board board, int row, int col, int value) {
    if (value == 0) return true;
    for (var i = 0; i < 9; i++) {
      if (i != col && board.get(row, i) == value) return false;
      if (i != row && board.get(i, col) == value) return false;
    }
    final boxRow = row - row % 3, boxCol = col - col % 3;
    for (var r = boxRow; r < boxRow + 3; r++) {
      for (var c = boxCol; c < boxCol + 3; c++) {
        if ((r != row || c != col) && board.get(r, c) == value) return false;
      }
    }
    return true;
  }

  /// Every filled cell that clashes with another, as (row, col) records.
  static Set<(int, int)> conflicts(Board board) => {
    for (var r = 0; r < 9; r++)
      for (var c = 0; c < 9; c++)
        if (!isValidMove(board, r, c, board.get(r, c))) (r, c),
  };

  static bool isSolved(Board board) => board.isFull && conflicts(board).isEmpty;
}
