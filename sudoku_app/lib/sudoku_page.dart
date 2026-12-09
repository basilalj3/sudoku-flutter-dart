import 'dart:async';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sudoku_core/sudoku_core.dart';

/// Runs the solver on a new isolate (its own thread and heap). It is a
/// top-level function so the closure captures only [givens], not the widget
/// state: everything a closure captures is copied to the new isolate.
Future<List<int>?> solveInBackground(String givens) =>
    Isolate.run(() => solvePuzzle(givens));

class SudokuPage extends StatefulWidget {
  const SudokuPage({super.key});

  @override
  State<SudokuPage> createState() => _SudokuPageState();
}

class _SudokuPageState extends State<SudokuPage> {
  List<Puzzle> _puzzles = [];
  Puzzle? _puzzle;
  Board? _board;
  (int, int)? _selected;
  Set<(int, int)> _conflicts = {};

  bool _useIsolate = true;
  bool _solving = false;
  String _status = 'Loading puzzles...';

  final Stopwatch _clock = Stopwatch();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadPuzzles();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  /// `await` lets the UI keep drawing while the asset file is read.
  Future<void> _loadPuzzles() async {
    try {
      final text = await rootBundle.loadString('assets/puzzles.json');
      final puzzles = parsePuzzles(text);
      if (puzzles.isEmpty) throw const FormatException('No puzzles found');
      _puzzles = puzzles;
      _start(puzzles.first);
    } catch (e) {
      // Bad JSON (FormatException), unknown difficulty (ArgumentError),
      // missing asset, ... all end up as a message instead of a crash.
      setState(() => _status = 'Could not load puzzles: $e');
    }
  }

  void _start(Puzzle puzzle) {
    setState(() {
      _puzzle = puzzle;
      _board = puzzle.toBoard();
      _selected = null;
      _conflicts = {};
      _status = '';
    });
    _restartClock();
  }

  void _restartClock() {
    _clock
      ..reset()
      ..start();
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => setState(() {}),
    );
  }

  void _stopClock(String message) {
    _clock.stop();
    _ticker?.cancel();
    setState(() => _status = message);
  }

  void _enter(int value) {
    final (board, selected) = (_board, _selected);
    // The clock stops once the puzzle is solved; then the board is locked
    // until Reset or another puzzle is chosen.
    if (board == null || selected == null || _solving || !_clock.isRunning) {
      return;
    }
    final (row, col) = selected;
    if (board.isGiven(row, col)) return;

    setState(() {
      board.set(row, col, value);
      _conflicts = MoveValidator.conflicts(board);
    });
    if (MoveValidator.isSolved(board)) _stopClock('Solved by you!');
  }

  void _reset() {
    setState(() {
      _board?.reset();
      _conflicts = {};
      _status = '';
    });
    _restartClock();
  }

  Future<void> _solve() async {
    final puzzle = _puzzle;
    if (puzzle == null) return;
    final givens = puzzle.givens;

    setState(() {
      _solving = true;
      _status = 'Solving...';
    });
    if (!_useIsolate) {
      // Let one frame draw the spinner first. The solver below then blocks
      // the UI thread, so the spinner freezes until it returns.
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    final stopwatch = Stopwatch()..start();
    final solution = _useIsolate
        ? await solveInBackground(givens)
        : solvePuzzle(givens);
    stopwatch.stop();
    if (!mounted || !identical(puzzle, _puzzle)) return;

    setState(() {
      _solving = false;
      if (solution != null) {
        _board!.fillFrom(solution);
        _conflicts = {};
      }
    });
    _stopClock(
      solution == null
          ? 'This puzzle has no solution.'
          : 'Solved in ${stopwatch.elapsedMilliseconds} ms '
                '(${_useIsolate ? 'background isolate' : 'UI thread'}).',
    );
  }

  @override
  Widget build(BuildContext context) {
    final seconds = _clock.elapsed.inSeconds;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sudoku'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}',
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButton<Puzzle>(
                      isExpanded: true,
                      value: _puzzle,
                      onChanged: _solving ? null : (p) => _start(p!),
                      items: [
                        for (final p in _puzzles)
                          DropdownMenuItem(
                            value: p,
                            child: Text('${p.id} (${p.difficulty.name})'),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text('Use Isolate'),
                  Switch(
                    value: _useIsolate,
                    onChanged: _solving
                        ? null
                        : (v) => setState(() => _useIsolate = v),
                  ),
                ],
              ),
              if (_board != null) _buildGrid(_board!),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var d = 1; d <= 9; d++)
                    OutlinedButton(
                      onPressed: () => _enter(d),
                      child: Text('$d'),
                    ),
                  OutlinedButton(
                    onPressed: () => _enter(0),
                    child: const Text('Erase'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton(
                    onPressed: _solving ? null : _solve,
                    child: const Text('Solve'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: _solving ? null : _reset,
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Keeps spinning only while the UI thread is free.
              if (_solving) const Center(child: CircularProgressIndicator()),
              Text(_status, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(Board board) {
    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(border: Border.all(width: 2)),
        child: Column(
          children: [
            for (var r = 0; r < 9; r++)
              Expanded(
                child: Row(
                  children: [
                    for (var c = 0; c < 9; c++)
                      Expanded(child: _buildCell(board, r, c)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCell(Board board, int r, int c) {
    final value = board.get(r, c);
    final given = board.isGiven(r, c);
    final color = _conflicts.contains((r, c))
        ? Colors.red.shade100
        : _selected == (r, c)
        ? Colors.indigo.shade100
        : Colors.white;
    const thin = BorderSide(color: Colors.grey, width: 0.5);
    const thick = BorderSide(width: 2);

    return GestureDetector(
      onTap: () => setState(() => _selected = (r, c)),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          border: Border(
            right: c == 8 ? BorderSide.none : (c % 3 == 2 ? thick : thin),
            bottom: r == 8 ? BorderSide.none : (r % 3 == 2 ? thick : thin),
          ),
        ),
        child: Text(
          value == 0 ? '' : '$value',
          style: TextStyle(
            fontSize: 24,
            fontWeight: given ? FontWeight.bold : FontWeight.normal,
            color: given ? Colors.black : Colors.indigo,
          ),
        ),
      ),
    );
  }
}
