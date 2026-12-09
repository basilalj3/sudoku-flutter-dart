import 'package:flutter/material.dart';

import 'sudoku_page.dart';

void main() => runApp(
  MaterialApp(
    title: 'Sudoku',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: Colors.indigo),
    home: const SudokuPage(),
  ),
);
