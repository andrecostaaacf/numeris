import 'words_en.dart';
import 'words_pt.dart';

class WordCard {
  const WordCard(this.word, this.definition);

  final String word;
  final String definition;
}

const cardsPerPack = 10;

enum CardLanguage {
  english('English', 'Word', 'Definition'),
  portuguese('Português', 'Palavra', 'Definição');

  const CardLanguage(this.label, this.wordLabel, this.definitionLabel);

  final String label;
  final String wordLabel;
  final String definitionLabel;

  List<WordCard> get cards => switch (this) {
    english => _english,
    portuguese => _portuguese,
  };

  int get packCount => cards.length ~/ cardsPerPack;

  /// The ten cards of pack [number], counted from 1.
  List<WordCard> pack(int number) =>
      cards.sublist((number - 1) * cardsPerPack, number * cardsPerPack);
}

final _english = _parse(englishCards);
final _portuguese = _parse(portugueseCards);

List<WordCard> _parse(String source) => [
  for (final line in source.trim().split('\n'))
    WordCard(
      line.substring(0, line.indexOf('|')),
      line.substring(line.indexOf('|') + 1),
    ),
];

/// A pack the player has opened. Kept forever so it can be replayed.
class CardPack {
  CardPack({
    required this.number,
    required this.opened,
    this.position = 0,
    this.plays = 0,
  });

  final int number;

  /// Day key, e.g. 2026-12-30.
  final String opened;

  /// Next card to show while the first run is unfinished.
  int position;

  /// Times played to the end.
  int plays;

  bool get finished => plays > 0;

  Map<String, Object?> toJson() => {
    'number': number,
    'opened': opened,
    'position': position,
    'plays': plays,
  };

  static CardPack? fromJson(Object? raw, CardLanguage language) {
    if (raw is! Map) return null;
    final number = raw['number'], position = raw['position'];
    if (number is! int || number < 1 || number > language.packCount) {
      return null;
    }
    return CardPack(
      number: number,
      opened: raw['opened'] is String ? raw['opened'] as String : '',
      position: position is int ? position.clamp(0, cardsPerPack - 1) : 0,
      plays: raw['plays'] is int ? raw['plays'] as int : 0,
    );
  }
}
