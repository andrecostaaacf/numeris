import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:numeris/cards/cards.dart';
import 'package:numeris/core/app_state.dart';
import 'package:numeris/main.dart';

int _hash(Iterable<String> words) {
  var h = 0x811c9dc5;
  for (final c in words.expand((w) => w.codeUnits)) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h;
}

void main() {
  test('banks fill whole packs with unique words', () {
    for (final l in CardLanguage.values) {
      expect(l.cards.length % cardsPerPack, 0, reason: l.name);
      expect(l.cards.map((c) => c.word).toSet().length, l.cards.length);
      expect(l.cards.map((c) => c.definition).toSet().length, l.cards.length);
      for (final c in l.cards) {
        expect(c.word, isNotEmpty);
        expect(c.definition, isNotEmpty);
        expect(c.definition.contains('|'), isFalse, reason: c.word);
      }
    }
  });

  // If this fails, words were reordered or removed, which changes packs people
  // have already played. Add new words at the end instead.
  test('the first 300 words of each bank never move', () {
    String head(CardLanguage l) =>
        _hash(l.cards.take(300).map((c) => c.word)).toRadixString(16);
    expect(head(CardLanguage.english), 'aedc5ddf');
    expect(head(CardLanguage.portuguese), 'b522bbe4');
  });

  test('packs open one at a time, per language, and survive a reset', () {
    final s = AppState();
    final first = s.openNextPack(CardLanguage.english)!;
    expect(s.openNextPack(CardLanguage.english), same(first));
    s.finishPack(first);
    expect(s.openNextPack(CardLanguage.english)!.number, 2);
    expect(s.cardPacks[CardLanguage.portuguese], isEmpty);
    s.clearProgress();
    expect(s.cardPacks[CardLanguage.english]!.length, 2);
  });

  test('there is no pack after the last', () {
    final s = AppState();
    for (var i = 0; i < CardLanguage.english.packCount; i++) {
      s.finishPack(s.openNextPack(CardLanguage.english)!);
    }
    expect(s.openNextPack(CardLanguage.english), isNull);
  });

  test('a pack survives being saved and loaded', () {
    final pack = CardPack(number: 3, opened: '2026-12-30', position: 4);
    final back = CardPack.fromJson(pack.toJson(), CardLanguage.english)!;
    expect(back.toJson(), pack.toJson());
    expect(CardPack.fromJson({'number': 999}, CardLanguage.english), isNull);
    expect(CardPack.fromJson('junk', CardLanguage.english), isNull);
  });

  testWidgets('reveal, next, finish, then choose the next ten', (tester) async {
    final s = AppState();
    await tester.pumpWidget(NumerisApp(state: s));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Word Cards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Word Cards'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start Pack 1'));
    await tester.pumpAndSettle();

    final cards = CardLanguage.english.pack(1);
    expect(find.text(cards[0].word), findsOneWidget);
    expect(find.text(cards[0].definition), findsNothing);
    await tester.tap(find.text(cards[0].word));
    await tester.pumpAndSettle();
    expect(find.text(cards[0].definition), findsOneWidget);
    await tester.tap(find.text('Next Card'));
    await tester.pumpAndSettle();
    expect(find.text(cards[1].word), findsOneWidget);
    expect(s.cardPacks[CardLanguage.english]!.single.position, 1);

    for (var i = 0; i < 18; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
    }
    expect(find.text('Pack 1 done'), findsOneWidget);
    expect(s.cardPacks[CardLanguage.english]!.single.plays, 1);

    await tester.tap(find.text('Next 10 Words'));
    await tester.pumpAndSettle();
    expect(find.text(CardLanguage.english.pack(2)[0].word), findsOneWidget);
    expect(s.cardPacks[CardLanguage.english]!.length, 2);
  });
}
