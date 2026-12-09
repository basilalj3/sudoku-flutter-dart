import 'package:sudoku_core/sudoku_core.dart';
import 'package:test/test.dart';

const easy =
    '530070000600195000098000060800060003400803001700020006060000280000419005000080079';
const easySolution =
    '534678912672195348198342567859761423426853791713924856961537284287419635345286179';

void main() {
  group('Board', () {
    test('parses an 81-character string', () {
      final board = Board.fromString(easy);
      expect(board.get(0, 0), 5);
      expect(board.get(0, 2), 0);
      expect(board.isGiven(0, 0), isTrue);
    });

    test('givens cannot be changed', () {
      expect(() => Board.fromString(easy).set(0, 0, 1), throwsStateError);
    });

    test('rejects a column outside 0-8', () {
      expect(() => Board.fromString(easy).get(0, 10), throwsRangeError);
    });
  });

  group('MoveValidator', () {
    final board = Board.fromString(easy);

    test('allows a digit that breaks no rule', () {
      expect(MoveValidator.isValidMove(board, 0, 2, 4), isTrue);
    });
    test('rejects a digit already in the row', () {
      expect(MoveValidator.isValidMove(board, 0, 2, 5), isFalse);
    });
    test('rejects a digit already in the column', () {
      expect(MoveValidator.isValidMove(board, 0, 2, 8), isFalse);
    });
    test('rejects a digit already in the 3x3 box', () {
      expect(MoveValidator.isValidMove(board, 1, 1, 9), isFalse);
    });
  });

  group('Solver', () {
    test('solves the easy puzzle to the known solution', () {
      expect(solvePuzzle(easy)!.join(), easySolution);
    });

    test('returns null for an impossible puzzle', () {
      // Row 0 holds 1-8 and column 8 already has a 9, so cell (0, 8) is stuck.
      final givens = '123456780${'0' * 27}000000009${'0' * 36}';
      expect(solvePuzzle(givens), isNull);
    });
  });

  test('parsePuzzles rejects a file in the wrong format', () {
    expect(() => parsePuzzles('{"items": []}'), throwsFormatException);
  });
}
