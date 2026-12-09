// Solver timing, to compare JIT and AOT:
//   JIT:  dart run bin/benchmark.dart [puzzles.json] [iterations]
//   AOT:  dart compile exe bin/benchmark.dart -o build/benchmark.exe
//         build/benchmark.exe [puzzles.json] [iterations]
import 'dart:io';

import 'package:sudoku_core/sudoku_core.dart';

const warmupRuns = 3;

Future<void> main(List<String> args) async {
  final path = args.isNotEmpty ? args[0] : '../sudoku_app/assets/puzzles.json';
  final iterations = args.length > 1 ? int.parse(args[1]) : 20;
  const isAot = bool.fromEnvironment('dart.vm.product');

  final puzzles = parsePuzzles(await File(path).readAsString());

  print('Mode: ${isAot ? 'AOT (dart compile exe)' : 'JIT (dart run)'}');
  print('Dart: ${Platform.version}');
  print('Runs: $iterations per puzzle, after $warmupRuns warm-up runs\n');
  print('| Puzzle | Cold (ms) | Min (ms) | Median (ms) | Mean (ms) |');
  print('|---|---:|---:|---:|---:|');

  for (final puzzle in puzzles) {
    final cold = timeSolve(puzzle.givens);
    for (var i = 0; i < warmupRuns; i++) {
      timeSolve(puzzle.givens);
    }
    final times = [
      for (var i = 0; i < iterations; i++) timeSolve(puzzle.givens),
    ]..sort();
    final mean = times.reduce((a, b) => a + b) / times.length;
    print(
      '| ${puzzle.id} | ${ms(cold)} | ${ms(times.first)} | '
      '${ms(times[times.length ~/ 2])} | ${ms(mean)} |',
    );
  }
}

/// Microseconds taken to solve one puzzle.
int timeSolve(String givens) {
  final stopwatch = Stopwatch()..start();
  if (solvePuzzle(givens) == null) throw StateError('Not solved');
  return stopwatch.elapsedMicroseconds;
}

String ms(num micros) => (micros / 1000).toStringAsFixed(2);
