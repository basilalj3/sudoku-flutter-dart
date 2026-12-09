# Sudoku in Dart and Flutter (CS3713T case study)

A Sudoku game used as the case study for evaluating the Dart language.

```
Sudoku-Project/
├── sudoku_core/                 Pure Dart package (no Flutter)
│   ├── lib/sudoku_core.dart         public API
│   ├── lib/src/board.dart           Board: 81 cells + "given" flags
│   ├── lib/src/validator.dart       MoveValidator: row / column / box rules
│   ├── lib/src/solver.dart          plain recursive backtracking solver
│   ├── lib/src/puzzle.dart          Puzzle + JSON parsing (Dart 3 patterns)
│   ├── bin/benchmark.dart           JIT vs AOT timing
│   └── test/sudoku_core_test.dart   9 unit tests
└── sudoku_app/                  Flutter UI (Windows desktop)
    ├── assets/puzzles.json          puzzles, loaded with async/await
    ├── lib/main.dart
    └── lib/sudoku_page.dart         grid, number pad, timer, Solve (Isolate) / Reset
```

## Environment used

| Item | Version |
|---|---|
| OS | Windows 11 Home, build 26300 (x64) |
| Flutter | 3.44.5, stable channel |
| Dart | 3.12.2 (the copy bundled with Flutter) |
| Visual Studio (for the Windows build) | Community 2026 18.5.2, "Desktop development with C++" |
| Packages | `test` ^1.25.6, `lints` ^6.0.0, `flutter_lints` ^6.0.0 |

The Flutter `bin` folder must be on `PATH`. No other environment variables are needed.

## Commands

Core logic (run inside `sudoku_core`):

```powershell
dart pub get
dart analyze
dart test
dart run bin/benchmark.dart
dart compile exe bin/benchmark.dart -o build/benchmark.exe
.\build\benchmark.exe
```

The benchmark takes two optional arguments: the puzzle file path and the number of runs
(the defaults are `../sudoku_app/assets/puzzles.json` and `20`).

The app (run inside `sudoku_app`):

```powershell
flutter pub get
flutter analyze
flutter run -d windows
flutter build windows --release
```

## Notes

* **Solve** runs the solver on a background isolate with `Isolate.run`, so the UI keeps responding.
  Turning off the "Use Isolate" switch runs the solver on the UI thread instead. On `expert-2`
  (about 1.4 s) you can see the spinner freeze.
* `puzzles.json` writes empty cells as `0` in some puzzles and as `.` in others, to show that the
  parser accepts both.
