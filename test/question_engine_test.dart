import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numeris/challenges/catalog.dart';
import 'package:numeris/challenges/logic.dart';
import 'package:numeris/challenges/puzzle.dart';
import 'package:numeris/core/session.dart';

void main() {
  test('every challenge generates valid puzzles at every level', () {
    for (final c in catalog) {
      for (var level = 1; level <= 5; level++) {
        final r = Random(level * 7919 + c.id.hashCode);
        for (var i = 0; i < 60; i++) {
          final p = c.generate(r, level);
          expect(p.question, isNotEmpty, reason: c.id);
          final a = p.answer;
          if (a is ChoiceAnswer) {
            expect(
              a.options.toSet().length,
              a.options.length,
              reason: '${c.id} duplicate options: ${p.question}',
            );
            expect(
              a.correct,
              inInclusiveRange(0, a.options.length - 1),
              reason: c.id,
            );
            expect(
              a.options.length,
              greaterThanOrEqualTo(2),
              reason: '${c.id}: ${p.question}',
            );
          }
          if (a is NumericAnswer) {
            expect(
              a.accepts(a.value),
              isTrue,
              reason: '${c.id}: ${p.question}',
            );
            if (!a.exact)
              expect(
                num.tryParse(a.value),
                isNotNull,
                reason: '${c.id}: ${a.value}',
              );
          }
        }
      }
    }
  });

  test('daily workout is the same for everyone on a date', () {
    final date = DateTime(2026, 12, 13);
    expect(
      SessionConfig.dailyChallenges(date),
      SessionConfig.dailyChallenges(date),
    );
    final a = PuzzleSource(SessionConfig.daily(date), (_) => 1);
    final b = PuzzleSource(SessionConfig.daily(date), (_) => 1);
    for (var i = 0; i < SessionConfig.daily(date).length; i++) {
      expect(a.next().$2.question, b.next().$2.question);
    }
  });

  test('numeric answers compare numerically unless exact', () {
    expect(const NumericAnswer('42').accepts('042'), isTrue);
    expect(const NumericAnswer('97.5', decimal: true).accepts('97.50'), isTrue);
    expect(const NumericAnswer('0123', exact: true).accepts('123'), isFalse);
  });

  test('sudoku solutions are valid grids', () {
    for (final (n, br, bc) in [(4, 2, 2), (6, 2, 3)]) {
      for (var seed = 0; seed < 40; seed++) {
        final (sol, givens) = makeSudoku(Random(seed), n, br, bc, 20);
        bool unique(Iterable<int> xs) => xs.toSet().length == n;
        for (var i = 0; i < n; i++) {
          expect(unique([for (var j = 0; j < n; j++) sol[i * n + j]]), isTrue);
          expect(unique([for (var j = 0; j < n; j++) sol[j * n + i]]), isTrue);
        }
        for (var r0 = 0; r0 < n; r0 += br) {
          for (var c0 = 0; c0 < n; c0 += bc) {
            expect(
              unique([
                for (var a = 0; a < br; a++)
                  for (var b = 0; b < bc; b++) sol[(r0 + a) * n + c0 + b],
              ]),
              isTrue,
            );
          }
        }
        expect(givens.where((g) => !g).length, greaterThan(0));
      }
    }
  });
}
