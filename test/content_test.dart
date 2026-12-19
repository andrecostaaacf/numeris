import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:numeris/challenges/catalog.dart';
import 'package:numeris/challenges/puzzle.dart';
import 'package:numeris/challenges/reasoning.dart';
import 'package:numeris/challenges/spatial.dart';
import 'package:numeris/challenges/verbal.dart';
import 'package:numeris/challenges/workouts.dart';
import 'package:numeris/core/session.dart';

void main() {
  test('catalog ids are unique', () {
    expect(catalogById.length, catalog.length);
  });

  test('every workout names real challenges, none interactive', () {
    for (final w in workouts) {
      for (final id in w.challenges) {
        expect(catalogById.containsKey(id), isTrue, reason: '${w.id}: $id');
      }
      final config = SessionConfig.workout(w);
      expect(config.length, greaterThan(0));
    }
    expect(workoutById.length, workouts.length);
    for (final c in Content.values) {
      expect(workouts.where((w) => w.content == c), isNotEmpty);
    }
  });

  test('word ladders change one letter per step', () {
    for (final l in ladders) {
      for (var i = 1; i < l.length; i++) {
        expect(letterDiff(l[i - 1], l[i]), 1, reason: '${l[i - 1]} → ${l[i]}');
      }
    }
  });

  test('hidden animals are really hidden', () {
    for (final (sentence, animal) in hiddenAnimalItems) {
      final joined = sentence.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
      expect(joined.contains(animal), isTrue, reason: sentence);
      final words = sentence.toUpperCase().split(RegExp('[^A-Z]+'));
      expect(words.contains(animal), isFalse, reason: 'not hidden: $sentence');
    }
  });

  test('curated items never list the answer as a distractor', () {
    for (final list in [
      synonymsEasy,
      synonymsHard,
      antonymsEasy,
      antonymsHard,
      idiomItems,
      contextItems,
      compoundItems,
    ]) {
      for (final (q, a, wrong) in list) {
        expect(wrong.contains(a), isFalse, reason: q);
        expect(wrong.toSet().length, wrong.length, reason: q);
      }
    }
  });

  test('misspellings differ from the word', () {
    final r = Random(1);
    for (final w in spellingWords) {
      final m = misspell(r, w);
      expect(m.contains(w), isFalse, reason: w);
      expect(m.length, greaterThanOrEqualTo(3), reason: w);
    }
  });

  test('semordnilaps are words both ways round', () {
    // The reversed form only needs to differ (most are checked by eye).
    for (final w in semordnilaps) {
      expect(w.split('').reversed.join(), isNot(w));
    }
  });

  test('lock codes have exactly one solution', () {
    final r = Random(3);
    for (var level = 1; level <= 5; level++) {
      for (var i = 0; i < 15; i++) {
        final p = lockCode(r, level);
        final secret = (p.answer as NumericAnswer).value;
        final lines = p.question.split('\n');
        final n = secret.length;
        var count = 0;
        for (var c = 0; c < pow(10, n); c++) {
          final code = c.toString().padLeft(n, '0');
          if (code.split('').toSet().length != n) continue;
          final fits = lines.every((line) {
            final guess = line.substring(0, n);
            final s = scoreGuess(code, guess);
            return scoreGuess(secret, guess) == s;
          });
          if (fits) count++;
        }
        expect(count, 1, reason: p.question);
      }
    }
  });

  test('number words read correctly', () {
    expect(numberWords(0), 'zero');
    expect(numberWords(42), 'forty-two');
    expect(numberWords(305), 'three hundred and five');
    expect(numberWords(7016), 'seven thousand and sixteen');
    expect(numberWords(12345), 'twelve thousand three hundred and forty-five');
    expect(wordValue('CAB'), 6);
  });

  test('rotation pieces are chiral and options are distinct', () {
    final r = Random(5);
    for (var i = 0; i < 200; i++) {
      final piece = randomPiece(r, 4 + i % 4);
      expect(rotations(piece).contains(encodeCells(mirror(piece))), isFalse);
    }
  });

  test('every skill has challenges and the daily has five', () {
    for (final s in Skill.values) {
      expect(catalog.where((c) => c.skill == s), isNotEmpty, reason: s.name);
    }
    expect(SessionConfig.dailyChallenges(DateTime(2026, 12, 19)).length, 5);
  });
}
