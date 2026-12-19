import 'package:flutter/cupertino.dart';

/// What a workout is made of, for filtering.
enum Content { numbers, words, both }

extension ContentText on Content {
  String get label => switch (this) {
    Content.numbers => 'Numbers',
    Content.words => 'Words',
    Content.both => 'Mixed',
  };
}

/// A curated group of challenges played together as one session.
class Workout {
  const Workout({
    required this.id,
    required this.title,
    required this.blurb,
    required this.icon,
    required this.color,
    required this.content,
    required this.challenges,
    this.perChallenge = 2,
    this.seconds,
    this.level,
  });

  final String id;
  final String title;
  final String blurb;
  final IconData icon;
  final Color color;
  final Content content;
  final List<String> challenges;

  /// Puzzles from each challenge, interleaved.
  final int perChallenge;

  /// Timed like an exam: as many as you can before the clock runs out.
  final int? seconds;
  final int? level;

  bool get timed => seconds != null;
}

const _blue = Color(0xFF007AFF);
const _pink = Color(0xFFFF2D55);
const _purple = Color(0xFF5856D6);
const _orange = Color(0xFFFF9500);
const _green = Color(0xFF34C759);
const _teal = Color(0xFF30B0C7);
const _indigo = Color(0xFFAF52DE);
const _red = Color(0xFFFF3B30);

const workouts = <Workout>[
  // ------------------------------------------------ exam-style (mixed)
  Workout(
    id: 'aptitude',
    title: 'Aptitude Test',
    blurb: 'CCAT-style: verbal, math, logic, spatial',
    icon: CupertinoIcons.timer,
    color: _red,
    content: Content.both,
    challenges: [
      'synonyms',
      'antonyms',
      'analogies',
      'context',
      'sequence',
      'percent',
      'words',
      'ifthen',
      'inequality',
      'matrix',
      'rotation',
      'letters',
      'table',
      'syllogism',
      'oddout',
    ],
    seconds: 480,
    level: 3,
  ),
  Workout(
    id: 'quickiq',
    title: 'Quick Test',
    blurb: 'Wonderlic-style, a bit of everything',
    icon: CupertinoIcons.stopwatch,
    color: _orange,
    content: Content.both,
    challenges: [
      'synonyms',
      'idioms',
      'arithmetic',
      'percent',
      'analogies',
      'sequence',
      'inequality',
      'spelling',
      'compare',
      'family',
      'dictionary',
    ],
    seconds: 240,
    level: 2,
  ),
  Workout(
    id: 'reasoning',
    title: 'Reasoning Exam',
    blurb: 'Codes, family trees, directions, rankings',
    icon: CupertinoIcons.compass,
    color: _purple,
    content: Content.both,
    challenges: [
      'coding',
      'family',
      'directions',
      'inequality',
      'ranking',
      'syllogism',
      'ifthen',
      'letters',
    ],
  ),
  // ------------------------------------------------ words
  Workout(
    id: 'vocabulary',
    title: 'Vocabulary',
    blurb: 'Synonyms, opposites, context and sayings',
    icon: CupertinoIcons.book,
    color: _pink,
    content: Content.words,
    challenges: ['synonyms', 'antonyms', 'context', 'idioms', 'belongs'],
  ),
  Workout(
    id: 'wordplay',
    title: 'Word Play',
    blurb: 'Anagrams, links, ladders and hidden words',
    icon: CupertinoIcons.textformat,
    color: _pink,
    content: Content.words,
    challenges: [
      'anagram',
      'links',
      'compound',
      'ladder',
      'hidden',
      'backwards',
      'vowelless',
      'hunt',
    ],
  ),
  Workout(
    id: 'sounds',
    title: 'Spelling & Sound',
    blurb: 'Spelling, rhymes, sound-alikes, alphabet order',
    icon: CupertinoIcons.speaker_2,
    color: _pink,
    content: Content.words,
    challenges: ['spelling', 'homophones', 'rhymes', 'dictionary'],
    perChallenge: 3,
  ),
  Workout(
    id: 'verbal',
    title: 'Verbal Reasoning',
    blurb: 'Analogies, categories, logic in words',
    icon: CupertinoIcons.quote_bubble,
    color: _indigo,
    content: Content.words,
    challenges: [
      'analogies',
      'belongs',
      'oddout',
      'syllogism',
      'ifthen',
      'links',
    ],
  ),
  Workout(
    id: 'wordmemory',
    title: 'Words to Remember',
    blurb: 'Lists, pairs and order of words',
    icon: CupertinoIcons.lightbulb,
    color: _green,
    content: Content.words,
    challenges: ['wordlist', 'pairs', 'orderrecall', 'stroop'],
  ),
  // ------------------------------------------------ numbers
  Workout(
    id: 'mental',
    title: 'Mental Math',
    blurb: 'Arithmetic, tables, order of operations',
    icon: CupertinoIcons.plus_slash_minus,
    color: _blue,
    content: Content.numbers,
    challenges: ['arithmetic', 'tables', 'missing', 'order', 'chain', 'powers'],
  ),
  Workout(
    id: 'patterns',
    title: 'Number Patterns',
    blurb: 'Sequences, machines, magic squares',
    icon: CupertinoIcons.waveform_path,
    color: _blue,
    content: Content.numbers,
    challenges: ['sequence', 'machine', 'magic', 'operators', 'shapes'],
  ),
  Workout(
    id: 'everyday',
    title: 'Everyday Math',
    blurb: 'Percentages, time, dates and estimates',
    icon: CupertinoIcons.cart,
    color: _blue,
    content: Content.numbers,
    challenges: [
      'percent',
      'fractions',
      'time',
      'calendar',
      'clock',
      'estimate',
      'average',
    ],
  ),
  Workout(
    id: 'numbersense',
    title: 'Number Sense',
    blurb: 'Compare, estimate, Roman and binary',
    icon: CupertinoIcons.number,
    color: _blue,
    content: Content.numbers,
    challenges: ['compare', 'sense', 'estimate', 'roman', 'binary'],
  ),
  Workout(
    id: 'digits',
    title: 'Digit Memory',
    blurb: 'Spans, chains and codes to keep in mind',
    icon: CupertinoIcons.memories,
    color: _green,
    content: Content.numbers,
    challenges: ['span', 'reverse', 'chain', 'flash', 'lockcode'],
  ),
  // ------------------------------------------------ both
  Workout(
    id: 'ciphers',
    title: 'Codes & Ciphers',
    blurb: 'Where letters become numbers',
    icon: CupertinoIcons.lock,
    color: _purple,
    content: Content.both,
    challenges: [
      'coding',
      'lettervalue',
      'alphabet',
      'lockcode',
      'roman',
      'binary',
    ],
  ),
  Workout(
    id: 'wordnumber',
    title: 'Words Meet Numbers',
    blurb: 'Number words, word problems, letter counts',
    icon: CupertinoIcons.textformat_123,
    color: _orange,
    content: Content.both,
    challenges: [
      'numwords',
      'words',
      'lettervalue',
      'lettercount',
      'table',
      'alphabet',
    ],
  ),
  Workout(
    id: 'spatial',
    title: 'Spatial',
    blurb: 'Matrices, rotation, mirrors, grids',
    icon: CupertinoIcons.cube,
    color: _teal,
    content: Content.both,
    challenges: ['matrix', 'rotation', 'mirror', 'gridpath', 'tiles', 'corsi'],
  ),
  Workout(
    id: 'focus',
    title: 'Sharp Focus',
    blurb: 'Interference, scanning, counting',
    icon: CupertinoIcons.scope,
    color: _orange,
    content: Content.both,
    challenges: [
      'stroop',
      'flanker',
      'oddglyph',
      'count',
      'lettercount',
      'hunt',
    ],
  ),
  Workout(
    id: 'teasers',
    title: 'Brain Teasers',
    blurb: 'Riddles, liars, codes and clocks',
    icon: CupertinoIcons.sparkles,
    color: _indigo,
    content: Content.both,
    challenges: ['teasers', 'knights', 'lockcode', 'links', 'hidden', 'clock'],
    perChallenge: 1,
  ),
  Workout(
    id: 'warmup',
    title: 'Morning Warm-up',
    blurb: 'Gentle and quick, a bit of everything',
    icon: CupertinoIcons.sunrise,
    color: _green,
    content: Content.both,
    challenges: [
      'arithmetic',
      'synonyms',
      'span',
      'compound',
      'stroop',
      'compare',
    ],
    level: 1,
  ),
];

final workoutById = {for (final w in workouts) w.id: w};
