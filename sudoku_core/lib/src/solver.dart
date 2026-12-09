import 'board.dart';
import 'validator.dart';

/// Plain recursive backtracking: find the first empty cell, try 1-9, and
/// undo the choice when the rest of the board cannot be completed.
bool solve(Board board) {
  for (var row = 0; row < 9; row++) {
    for (var col = 0; col < 9; col++) {
      if (board.get(row, col) != 0) continue;
      for (var value = 1; value <= 9; value++) {
        if (MoveValidator.isValidMove(board, row, col, value)) {
          board.set(row, col, value);
          if (solve(board)) return true;
          board.set(row, col, 0);
        }
      }
      return false; // no digit fits this cell
    }
  }
  return true; // no empty cell left
}

/// Solves a puzzle given as an 81-character string. Takes and returns plain
/// data, so it can be the body of `Isolate.run`.
List<int>? solvePuzzle(String givens) {
  final board = Board.fromString(givens);
  if (MoveValidator.conflicts(board).isNotEmpty) return null;
  return solve(board) ? board.cells : null;
}
