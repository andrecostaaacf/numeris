import 'dart:math';

import 'puzzle.dart';
import 'words.dart';

// Curated items: (prompt, answer, hand-picked wrong options).
// Distractors are chosen so that exactly one option is defensible.

typedef Item = (String, String, List<String>);

// ---------------------------------------------------------------- synonyms

const synonymsEasy = <Item>[
  ('big', 'large', ['small', 'quick', 'heavy']),
  ('happy', 'glad', ['sad', 'tired', 'loud']),
  ('fast', 'quick', ['slow', 'late', 'weak']),
  ('begin', 'start', ['finish', 'follow', 'wait']),
  ('shout', 'yell', ['whisper', 'listen', 'sing']),
  ('smart', 'clever', ['dull', 'lazy', 'rude']),
  ('rich', 'wealthy', ['poor', 'famous', 'honest']),
  ('easy', 'simple', ['hard', 'boring', 'strange']),
  ('shut', 'close', ['open', 'break', 'lift']),
  ('gift', 'present', ['price', 'letter', 'party']),
  ('end', 'finish', ['start', 'middle', 'pause']),
  ('angry', 'furious', ['calm', 'afraid', 'bored']),
  ('tiny', 'little', ['huge', 'round', 'light']),
  ('hurry', 'rush', ['wait', 'rest', 'wander']),
  ('brave', 'courageous', ['scared', 'careless', 'polite']),
  ('quiet', 'silent', ['noisy', 'empty', 'bright']),
  ('correct', 'right', ['wrong', 'early', 'final']),
  ('often', 'frequently', ['rarely', 'never', 'later']),
  ('buy', 'purchase', ['sell', 'borrow', 'owe']),
  ('choose', 'select', ['refuse', 'lose', 'ignore']),
];

const synonymsHard = <Item>[
  ('abundant', 'plentiful', ['scarce', 'hidden', 'costly']),
  ('candid', 'frank', ['secretive', 'polite', 'timid']),
  ('diligent', 'hardworking', ['lazy', 'careless', 'clumsy']),
  ('frugal', 'thrifty', ['wasteful', 'generous', 'greedy']),
  ('gregarious', 'sociable', ['shy', 'grumpy', 'solitary']),
  ('immense', 'enormous', ['tiny', 'average', 'narrow']),
  ('jovial', 'cheerful', ['gloomy', 'serious', 'sleepy']),
  ('lucid', 'clear', ['confused', 'dark', 'loud']),
  ('meticulous', 'careful', ['sloppy', 'hasty', 'clumsy']),
  ('novice', 'beginner', ['expert', 'teacher', 'rival']),
  ('obsolete', 'outdated', ['modern', 'useful', 'rare']),
  ('ponder', 'consider', ['ignore', 'forget', 'rush']),
  ('reluctant', 'unwilling', ['eager', 'ready', 'able']),
  ('scarce', 'rare', ['plentiful', 'cheap', 'common']),
  ('tranquil', 'calm', ['chaotic', 'noisy', 'tense']),
  ('wary', 'cautious', ['reckless', 'trusting', 'careless']),
  ('zealous', 'eager', ['indifferent', 'lazy', 'bored']),
  ('benevolent', 'kind', ['cruel', 'selfish', 'stern']),
  ('deceive', 'mislead', ['inform', 'reveal', 'help']),
  ('elated', 'overjoyed', ['miserable', 'worried', 'calm']),
  ('futile', 'pointless', ['useful', 'effective', 'vital']),
  ('hinder', 'obstruct', ['help', 'speed', 'support']),
  ('lethargic', 'sluggish', ['energetic', 'lively', 'alert']),
  ('mundane', 'ordinary', ['exciting', 'unusual', 'rare']),
  ('prudent', 'wise', ['reckless', 'foolish', 'hasty']),
  ('tedious', 'boring', ['exciting', 'short', 'easy']),
  ('vivid', 'bright', ['dull', 'pale', 'faint']),
  ('concise', 'brief', ['wordy', 'lengthy', 'vague']),
  ('hostile', 'unfriendly', ['friendly', 'welcoming', 'kind']),
  ('feasible', 'possible', ['impossible', 'unlikely', 'illegal']),
];

const antonymsEasy = <Item>[
  ('hot', 'cold', ['warm', 'wet', 'bright']),
  ('early', 'late', ['soon', 'quick', 'first']),
  ('full', 'empty', ['heavy', 'round', 'whole']),
  ('push', 'pull', ['press', 'shove', 'lift']),
  ('above', 'below', ['over', 'beside', 'near']),
  ('strong', 'weak', ['tough', 'solid', 'big']),
  ('arrive', 'leave', ['come', 'reach', 'enter']),
  ('accept', 'refuse', ['take', 'allow', 'receive']),
  ('always', 'never', ['often', 'usually', 'ever']),
  ('noisy', 'quiet', ['loud', 'busy', 'wild']),
  ('borrow', 'lend', ['take', 'owe', 'keep']),
  ('win', 'lose', ['gain', 'earn', 'beat']),
  ('friend', 'enemy', ['ally', 'partner', 'mate']),
  ('increase', 'decrease', ['grow', 'raise', 'expand']),
  ('float', 'sink', ['drift', 'swim', 'rise']),
  ('generous', 'selfish', ['kind', 'giving', 'rich']),
  ('hide', 'reveal', ['conceal', 'cover', 'keep']),
  ('rough', 'smooth', ['coarse', 'harsh', 'rocky']),
  ('shallow', 'deep', ['low', 'thin', 'flat']),
  ('ancient', 'modern', ['old', 'antique', 'aged']),
];

const antonymsHard = <Item>[
  ('abundant', 'scarce', ['plentiful', 'ample', 'lavish']),
  ('brave', 'cowardly', ['bold', 'heroic', 'daring']),
  ('expand', 'contract', ['grow', 'widen', 'swell']),
  ('humble', 'arrogant', ['modest', 'meek', 'shy']),
  ('transparent', 'opaque', ['clear', 'glassy', 'sheer']),
  ('optimistic', 'pessimistic', ['hopeful', 'cheerful', 'positive']),
  ('permanent', 'temporary', ['lasting', 'stable', 'fixed']),
  ('ascend', 'descend', ['climb', 'rise', 'mount']),
  ('praise', 'blame', ['applaud', 'admire', 'thank']),
  ('victory', 'defeat', ['triumph', 'success', 'win']),
  ('verbose', 'concise', ['wordy', 'lengthy', 'rambling']),
  ('frequent', 'rare', ['common', 'regular', 'usual']),
  ('artificial', 'natural', ['fake', 'synthetic', 'false']),
  ('include', 'exclude', ['contain', 'involve', 'add']),
  ('maximum', 'minimum', ['most', 'peak', 'highest']),
  ('vague', 'precise', ['unclear', 'hazy', 'loose']),
  ('rigid', 'flexible', ['stiff', 'firm', 'solid']),
  ('hostile', 'friendly', ['angry', 'aggressive', 'cold']),
  ('former', 'latter', ['previous', 'earlier', 'prior']),
  ('inferior', 'superior', ['lesser', 'lower', 'worse']),
];

Puzzle _pickItem(
  Random r,
  Item item,
  String question, {
  String? instruction,
  String? explanation,
}) => Puzzle(
  question: question,
  instruction: instruction,
  answer: choices(r, item.$2, item.$3),
  explanation: explanation,
);

Puzzle synonyms(Random r, int l) {
  final item = pick(
    r,
    l <= 2
        ? synonymsEasy
        : (l == 3 ? [...synonymsEasy, ...synonymsHard] : synonymsHard),
  );
  return _pickItem(
    r,
    item,
    item.$1.toUpperCase(),
    instruction: 'Closest in meaning',
  );
}

Puzzle antonyms(Random r, int l) {
  final item = pick(
    r,
    l <= 2
        ? antonymsEasy
        : (l == 3 ? [...antonymsEasy, ...antonymsHard] : antonymsHard),
  );
  return _pickItem(
    r,
    item,
    item.$1.toUpperCase(),
    instruction: 'Opposite in meaning',
  );
}

// ---------------------------------------------------------------- analogies

/// (A, B, C, answer, distractors): A is to B as C is to answer.
const analogyItems = <(String, String, String, String, List<String>)>[
  ('Bird', 'nest', 'Bee', 'hive', ['honey', 'flower', 'wax']),
  ('Puppy', 'dog', 'Kitten', 'cat', ['mouse', 'milk', 'lion']),
  ('Hand', 'glove', 'Foot', 'sock', ['toe', 'leg', 'knee']),
  ('Pen', 'write', 'Knife', 'cut', ['fork', 'sharp', 'kitchen']),
  ('Day', 'night', 'Hot', 'cold', ['warm', 'sun', 'fire']),
  ('Book', 'library', 'Painting', 'gallery', ['artist', 'frame', 'brush']),
  ('Fish', 'water', 'Bird', 'air', ['feather', 'nest', 'tree']),
  ('Doctor', 'hospital', 'Teacher', 'school', ['student', 'lesson', 'book']),
  ('Cow', 'calf', 'Horse', 'foal', ['pony', 'stable', 'mare']),
  ('Wing', 'bird', 'Fin', 'fish', ['water', 'scale', 'swim']),
  ('Author', 'novel', 'Composer', 'symphony', ['piano', 'singer', 'concert']),
  ('Glove', 'hand', 'Hat', 'head', ['hair', 'coat', 'cap']),
  ('Thirsty', 'drink', 'Hungry', 'eat', ['sleep', 'cook', 'run']),
  ('Finger', 'hand', 'Toe', 'foot', ['nail', 'leg', 'shoe']),
  ('Sheep', 'flock', 'Wolf', 'pack', ['herd', 'den', 'howl']),
  ('Seed', 'tree', 'Egg', 'bird', ['shell', 'nest', 'yolk']),
  ('Ear', 'hear', 'Eye', 'see', ['blink', 'face', 'glasses']),
  ('Painter', 'brush', 'Writer', 'pen', ['book', 'story', 'reader']),
  (
    'Clock',
    'time',
    'Thermometer',
    'temperature',
    ['heat', 'weather', 'mercury'],
  ),
  ('Lion', 'roar', 'Snake', 'hiss', ['bite', 'crawl', 'venom']),
  ('Tall', 'short', 'Wide', 'narrow', ['broad', 'long', 'thick']),
  ('Page', 'book', 'Brick', 'wall', ['clay', 'red', 'cement']),
  ('Winter', 'cold', 'Summer', 'hot', ['spring', 'beach', 'rain']),
  ('Caterpillar', 'butterfly', 'Tadpole', 'frog', ['pond', 'fish', 'egg']),
  ('Library', 'books', 'Wardrobe', 'clothes', ['wood', 'mirror', 'room']),
  ('Pilot', 'plane', 'Driver', 'car', ['road', 'wheel', 'licence']),
  ('Water', 'thirst', 'Food', 'hunger', ['plate', 'taste', 'cook']),
  ('Sculptor', 'statue', 'Poet', 'poem', ['rhyme', 'book', 'reader']),
  ('Second', 'minute', 'Minute', 'hour', ['day', 'clock', 'time']),
  ('Island', 'ocean', 'Oasis', 'desert', ['water', 'palm', 'sand']),
  ('Key', 'lock', 'Password', 'account', ['keyboard', 'secret', 'letter']),
  ('Bread', 'baker', 'Shoes', 'cobbler', ['shop', 'leather', 'foot']),
  ('Breakfast', 'morning', 'Dinner', 'evening', ['food', 'table', 'lunch']),
  ('North', 'south', 'East', 'west', ['left', 'up', 'sun']),
];

Puzzle analogies(Random r, int l) {
  final a = pick(r, analogyItems);
  return Puzzle(
    question: '${a.$1} : ${capitalise(a.$2)}\n${a.$3} : ?',
    instruction: 'A is to B as C is to …',
    answer: choices(r, a.$4, a.$5),
  );
}

// ---------------------------------------------------------------- idioms

const idiomItems = <Item>[
  ('Break the ___', 'ice', ['glass', 'bread', 'door']),
  ('A piece of ___', 'cake', ['bread', 'cheese', 'toast']),
  ('Spill the ___', 'beans', ['rice', 'water', 'peas']),
  ('Under the ___', 'weather', ['table', 'sea', 'bridge']),
  ('Bite the ___', 'bullet', ['apple', 'coin', 'rope']),
  ('Once in a blue ___', 'moon', ['sky', 'sea', 'day']),
  ('Let the cat out of the ___', 'bag', ['house', 'box', 'room']),
  ('Cost an arm and a ___', 'leg', ['hand', 'foot', 'head']),
  ('Hit the nail on the ___', 'head', ['wall', 'thumb', 'tip']),
  ('The ball is in your ___', 'court', ['hand', 'field', 'park']),
  ('Barking up the wrong ___', 'tree', ['dog', 'road', 'hill']),
  ('Burn the midnight ___', 'oil', ['candle', 'wood', 'coal']),
  ('Every cloud has a silver ___', 'lining', ['edge', 'ring', 'moon']),
  ('Kill two birds with one ___', 'stone', ['shot', 'arrow', 'blow']),
  ('When pigs ___', 'fly', ['sing', 'swim', 'dance']),
  ('Actions speak louder than ___', 'words', ['voices', 'thoughts', 'plans']),
  ("Don't judge a book by its ___", 'cover', ['title', 'author', 'pages']),
  ('The early bird catches the ___', 'worm', ['fish', 'bug', 'seed']),
  ('Better late than ___', 'never', ['sorry', 'early', 'sooner']),
  ('Add fuel to the ___', 'fire', ['car', 'engine', 'lamp']),
  ('Beat around the ___', 'bush', ['tree', 'house', 'block']),
  ('Skating on thin ___', 'ice', ['air', 'paper', 'glass']),
  ('Back to the drawing ___', 'board', ['table', 'room', 'paper']),
  ("Rome wasn't built in a ___", 'day', ['week', 'year', 'month']),
  ('A blessing in ___', 'disguise', ['time', 'secret', 'heaven']),
  ("Don't cry over spilt ___", 'milk', ['tea', 'water', 'wine']),
  ('The tip of the ___', 'iceberg', ['mountain', 'pen', 'finger']),
  ('Get cold ___', 'feet', ['hands', 'ears', 'toes']),
  ('In hot ___', 'water', ['soup', 'oil', 'sun']),
  ('Bite off more than you can ___', 'chew', ['eat', 'swallow', 'hold']),
  ('Throw in the ___', 'towel', ['bag', 'sock', 'ball']),
];

Puzzle idioms(Random r, int l) {
  final item = pick(r, idiomItems);
  return _pickItem(r, item, item.$1, instruction: 'Complete the saying');
}

// ---------------------------------------------------------------- context

const contextItems = <Item>[
  (
    'After running the marathon, she was completely ___.',
    'exhausted',
    ['energetic', 'bored', 'early'],
  ),
  (
    'The instructions were so ___ that nobody understood them.',
    'confusing',
    ['simple', 'short', 'helpful'],
  ),
  (
    'He was ___ to admit he had made a mistake.',
    'reluctant',
    ['eager', 'proud', 'quick'],
  ),
  (
    'The museum displays ___ coins from Roman times.',
    'ancient',
    ['modern', 'digital', 'future'],
  ),
  (
    'Please be ___ — the baby is sleeping.',
    'quiet',
    ['loud', 'awake', 'hungry'],
  ),
  (
    'Despite the rain, the picnic was a great ___.',
    'success',
    ['failure', 'storm', 'mistake'],
  ),
  (
    'She ___ the invitation because she was busy.',
    'declined',
    ['accepted', 'painted', 'cooked'],
  ),
  (
    'The bridge was closed because it was no longer ___.',
    'safe',
    ['wet', 'long', 'open'],
  ),
  (
    'His speech was so ___ that people cried.',
    'moving',
    ['boring', 'quiet', 'dull'],
  ),
  (
    'We need to ___ water during the drought.',
    'conserve',
    ['waste', 'spill', 'boil'],
  ),
  (
    'The weather is ___; it changes every hour.',
    'unpredictable',
    ['constant', 'frozen', 'delicious'],
  ),
  (
    'The team ___ after losing their best player.',
    'struggled',
    ['celebrated', 'laughed', 'slept'],
  ),
  (
    'She spoke so ___ that we could barely hear her.',
    'softly',
    ['loudly', 'clearly', 'angrily'],
  ),
  (
    'The old map was ___ and hard to read.',
    'faded',
    ['new', 'bright', 'digital'],
  ),
  (
    'Please ___ your seatbelt before we drive.',
    'fasten',
    ['remove', 'wash', 'paint'],
  ),
  (
    "The price was too ___, so we didn't buy it.",
    'high',
    ['low', 'cheap', 'small'],
  ),
  (
    'He felt ___ when he finally finished the project.',
    'relieved',
    ['worried', 'hungry', 'lost'],
  ),
  (
    'The scientist made an important ___ in her lab.',
    'discovery',
    ['holiday', 'breakfast', 'argument'],
  ),
  (
    'The two brothers look so ___ that people mix them up.',
    'alike',
    ['different', 'tall', 'angry'],
  ),
  (
    'Water ___ at 100 degrees Celsius.',
    'boils',
    ['freezes', 'melts', 'shrinks'],
  ),
];

Puzzle wordInContext(Random r, int l) {
  final item = pick(r, contextItems);
  return _pickItem(
    r,
    item,
    item.$1,
    instruction: 'Pick the word that fits best',
  );
}

// ---------------------------------------------------------------- spelling

const spellingWords = [
  'accommodate',
  'necessary',
  'separate',
  'definitely',
  'rhythm',
  'conscience',
  'embarrass',
  'millennium',
  'occurrence',
  'privilege',
  'recommend',
  'receive',
  'believe',
  'calendar',
  'cemetery',
  'colleague',
  'committee',
  'guarantee',
  'harass',
  'independent',
  'maintenance',
  'mischievous',
  'noticeable',
  'occasionally',
  'perseverance',
  'possession',
  'questionnaire',
  'restaurant',
  'threshold',
  'tomorrow',
  'unnecessary',
  'weird',
  'Wednesday',
  'February',
  'government',
  'environment',
  'pronunciation',
  'acquire',
  'address',
  'argument',
  'beginning',
  'business',
  'existence',
  'foreign',
  'grammar',
  'immediately',
  'knowledge',
  'library',
  'achieve',
  'apparent',
  'bizarre',
  'conscious',
  'discipline',
  'exaggerate',
  'fluorescent',
  'hierarchy',
  'hygiene',
  'leisure',
  'liaison',
  'miniature',
  'parallel',
  'playwright',
  'publicly',
  'referred',
  'sergeant',
  'supersede',
  'tendency',
  'truly',
  'vacuum',
  'villain',
];

const _vowels = 'aeiou';

/// Produces plausible misspellings of [w].
Set<String> misspell(Random r, String w) {
  final out = <String>{};
  final lower = w.toLowerCase();
  String keepCase(String x) => w[0] == w[0].toUpperCase() ? capitalise(x) : x;
  for (var tries = 0; tries < 200 && out.length < 6; tries++) {
    var x = lower;
    switch (r.nextInt(5)) {
      case 0: // undouble
        final doubles = [
          for (var i = 1; i < x.length; i++)
            if (x[i] == x[i - 1]) i,
        ];
        if (doubles.isEmpty) continue;
        final i = pick(r, doubles);
        x = x.substring(0, i) + x.substring(i + 1);
      case 1: // double a consonant
        final i = ri(r, 1, x.length - 2);
        if (_vowels.contains(x[i]) || x[i] == x[i - 1] || x[i] == x[i + 1])
          continue;
        x = x.substring(0, i + 1) + x[i] + x.substring(i + 1);
      case 2: // ie <-> ei
        if (x.contains('ie')) {
          x = x.replaceFirst('ie', 'ei');
        } else if (x.contains('ei')) {
          x = x.replaceFirst('ei', 'ie');
        } else {
          continue;
        }
      case 3: // swap a vowel
        final idx = [
          for (var i = 1; i < x.length; i++)
            if (_vowels.contains(x[i])) i,
        ];
        if (idx.isEmpty) continue;
        final i = pick(r, idx);
        final v = pick(r, _vowels.split('').where((c) => c != x[i]).toList());
        x = x.substring(0, i) + v + x.substring(i + 1);
      default: // drop a letter
        final i = ri(r, 1, x.length - 2);
        x = x.substring(0, i) + x.substring(i + 1);
    }
    if (x != lower) out.add(keepCase(x));
  }
  return out;
}

Puzzle spelling(Random r, int l) {
  final w = pick(r, spellingWords);
  return Puzzle(
    question: 'Which is spelled correctly?',
    answer: choices(r, w, shuffled(r, misspell(r, w))),
  );
}

// ---------------------------------------------------------------- sounds

const homophonePairs = [
  ('knight', 'night'),
  ('pair', 'pear'),
  ('flour', 'flower'),
  ('sea', 'see'),
  ('weak', 'week'),
  ('mail', 'male'),
  ('hair', 'hare'),
  ('sun', 'son'),
  ('write', 'right'),
  ('whole', 'hole'),
  ('piece', 'peace'),
  ('bear', 'bare'),
  ('tail', 'tale'),
  ('meat', 'meet'),
  ('plain', 'plane'),
  ('blew', 'blue'),
  ('sail', 'sale'),
  ('road', 'rode'),
  ('steal', 'steel'),
  ('wait', 'weight'),
  ('threw', 'through'),
  ('knows', 'nose'),
  ('reign', 'rain'),
  ('allowed', 'aloud'),
  ('brake', 'break'),
  ('knot', 'not'),
  ('sent', 'scent'),
  ('wear', 'where'),
  ('berry', 'bury'),
  ('dear', 'deer'),
];

Puzzle homophones(Random r, int l) {
  final pair = pick(r, homophonePairs);
  final flip = r.nextBool();
  final word = flip ? pair.$2 : pair.$1;
  final answer = flip ? pair.$1 : pair.$2;
  final others = shuffled(
    r,
    homophonePairs.where((p) => p != pair),
  ).map((p) => r.nextBool() ? p.$1 : p.$2);
  return Puzzle(
    question: word.toUpperCase(),
    instruction: 'Which word sounds exactly the same?',
    answer: choices(r, answer, others),
  );
}

const rhymeGroups = [
  ['light', 'night', 'kite', 'white', 'bite', 'write', 'height', 'quite'],
  ['cake', 'lake', 'break', 'steak', 'snake', 'wake', 'shake'],
  ['blue', 'shoe', 'through', 'glue', 'true', 'few', 'zoo'],
  ['door', 'four', 'more', 'floor', 'roar', 'shore'],
  ['stone', 'phone', 'loan', 'bone', 'own', 'grown', 'known'],
  ['chair', 'bear', 'where', 'care', 'pear', 'stair', 'square'],
  ['high', 'eye', 'fly', 'buy', 'sky', 'tie', 'sigh'],
  ['cheese', 'please', 'keys', 'trees', 'sneeze', 'breeze'],
  ['boat', 'note', 'wrote', 'coat', 'goat', 'throat'],
  ['moon', 'tune', 'spoon', 'June', 'soon', 'balloon'],
  ['rain', 'plane', 'chain', 'train', 'lane', 'brain'],
  ['bread', 'said', 'head', 'red', 'bed', 'shed'],
];

/// Look-alike words that do *not* rhyme with the group.
const rhymeTraps = <int, List<String>>{
  0: ['eight', 'weight'],
  4: ['gone', 'done', 'one'],
  11: ['bead', 'plead'],
  2: ['cough', 'though'],
};

Puzzle rhymes(Random r, int l) {
  final g = r.nextInt(rhymeGroups.length);
  final group = shuffled(r, rhymeGroups[g]);
  final word = group[0], answer = group[1];
  final others = <String>[
    if (l >= 3) ...?rhymeTraps[g],
    ...shuffled(r, [
      for (var i = 0; i < rhymeGroups.length; i++)
        if (i != g) ...rhymeGroups[i],
    ]),
  ];
  return Puzzle(
    question: word.toUpperCase(),
    instruction: 'Which word rhymes?',
    answer: choices(r, answer, l >= 3 ? others : shuffled(r, others)),
  );
}

// ---------------------------------------------------------------- word links

/// Compound remote associates: one word links all three.
const remoteAssociates = <(String, String, String, String)>[
  ('cottage', 'swiss', 'cake', 'cheese'),
  ('cream', 'skate', 'water', 'ice'),
  ('loser', 'throat', 'spot', 'sore'),
  ('show', 'life', 'row', 'boat'),
  ('night', 'wrist', 'stop', 'watch'),
  ('duck', 'fold', 'dollar', 'bill'),
  ('rocking', 'wheel', 'high', 'chair'),
  ('dew', 'comb', 'bee', 'honey'),
  ('fountain', 'baking', 'pop', 'soda'),
  ('preserve', 'ranger', 'tropical', 'forest'),
  ('aid', 'rubber', 'wagon', 'band'),
  ('flake', 'mobile', 'cone', 'snow'),
  ('cracker', 'fly', 'fighter', 'fire'),
  ('safety', 'cushion', 'point', 'pin'),
  ('cane', 'daddy', 'plum', 'sugar'),
  ('dream', 'break', 'light', 'day'),
  ('fish', 'mine', 'rush', 'gold'),
  ('political', 'surprise', 'line', 'party'),
  ('measure', 'worm', 'video', 'tape'),
  ('high', 'district', 'house', 'school'),
  ('sense', 'courtesy', 'place', 'common'),
  ('worm', 'shelf', 'end', 'book'),
  ('piece', 'mind', 'dating', 'game'),
  ('flower', 'friend', 'scout', 'girl'),
  ('river', 'note', 'account', 'bank'),
  ('print', 'berry', 'bird', 'blue'),
  ('pie', 'luck', 'belly', 'pot'),
  ('opera', 'hand', 'dish', 'soap'),
  ('fur', 'rack', 'tail', 'coat'),
  ('hound', 'pressure', 'shot', 'blood'),
  ('way', 'board', 'sleep', 'walk'),
  ('tooth', 'potato', 'heart', 'sweet'),
  ('key', 'wall', 'precious', 'stone'),
  ('bass', 'complex', 'sleep', 'deep'),
  ('room', 'blood', 'salts', 'bath'),
  ('pine', 'crab', 'sauce', 'apple'),
  ('sore', 'shoulder', 'sweat', 'cold'),
  ('house', 'thumb', 'pepper', 'green'),
  ('carpet', 'alert', 'ink', 'red'),
  ('falling', 'actor', 'dust', 'star'),
  ('light', 'birthday', 'stick', 'candle'),
  ('spoon', 'cloth', 'card', 'table'),
  ('chamber', 'staff', 'box', 'music'),
  ('palm', 'shoe', 'house', 'tree'),
  ('wise', 'work', 'tower', 'clock'),
  ('stick', 'maker', 'point', 'match'),
  ('break', 'bean', 'cake', 'coffee'),
];

Puzzle wordLinks(Random r, int l) {
  final t = pick(r, remoteAssociates);
  final others = shuffled(
    r,
    remoteAssociates.where((x) => x.$4 != t.$4),
  ).map((x) => x.$4);
  return Puzzle(
    question:
        '${t.$1.toUpperCase()}   ${t.$2.toUpperCase()}   ${t.$3.toUpperCase()}',
    instruction: 'One word goes with all three',
    answer: choices(r, t.$4, others),
  );
}

/// (first part, second part, wrong second parts)
const compoundItems = <Item>[
  ('RAIN', 'bow', ['cup', 'step', 'nose']),
  ('SUN', 'flower', ['book', 'chair', 'plate']),
  ('FOOT', 'ball', ['cake', 'lamp', 'ring']),
  ('TOOTH', 'brush', ['ball', 'cake', 'door']),
  ('BUTTER', 'fly', ['book', 'hat', 'sun']),
  ('KEY', 'board', ['cake', 'fish', 'rain']),
  ('NOTE', 'book', ['fish', 'rain', 'ball']),
  ('PAN', 'cake', ['book', 'door', 'ship']),
  ('BED', 'room', ['fish', 'cake', 'rain']),
  ('AIR', 'port', ['book', 'cake', 'fish']),
  ('STAR', 'fish', ['book', 'cup', 'door']),
  ('SNOW', 'man', ['cup', 'book', 'door']),
  ('POP', 'corn', ['book', 'ship', 'door']),
  ('DOOR', 'bell', ['fish', 'cake', 'rain']),
  ('HOME', 'work', ['fish', 'cake', 'ball']),
  ('MOON', 'light', ['cake', 'fish', 'book']),
  ('SEA', 'shell', ['book', 'cake', 'cup']),
  ('WATER', 'melon', ['book', 'cup', 'hat']),
  ('GOLD', 'fish', ['book', 'rain', 'door']),
  ('GRASS', 'hopper', ['book', 'cake', 'door']),
  ('HONEY', 'moon', ['book', 'ship', 'door']),
  ('JELLY', 'fish', ['book', 'door', 'cup']),
  ('LIGHT', 'house', ['book', 'cake', 'cup']),
  ('NEWS', 'paper', ['fish', 'cake', 'door']),
  ('NIGHT', 'mare', ['book', 'cup', 'fish']),
  ('SCARE', 'crow', ['book', 'fish', 'door']),
  ('WIND', 'mill', ['book', 'cake', 'fish']),
  ('WHEEL', 'chair', ['book', 'cake', 'fish']),
  ('THUNDER', 'storm', ['book', 'cake', 'cup']),
];

Puzzle compoundWords(Random r, int l) {
  final item = pick(r, compoundItems);
  return Puzzle(
    question: '${item.$1} + ?',
    instruction: 'Which makes one real word?',
    answer: choices(r, item.$2, item.$3),
    explanation: '${item.$1.toLowerCase()}${item.$2}',
  );
}

// ---------------------------------------------------------------- wordplay

/// Words that spell another word backwards.
const semordnilaps = [
  'stressed',
  'drawer',
  'live',
  'star',
  'stop',
  'part',
  'lived',
  'spoons',
  'diaper',
  'deliver',
  'regal',
  'sleek',
  'smart',
  'wolf',
  'time',
  'keep',
  'ward',
  'tips',
  'straw',
  'reed',
  'loop',
  'rail',
  'strap',
  'gum',
  'pan',
  'won',
  'net',
  'golf',
  'denim',
  'flow',
  'trap',
  'peek',
  'draw',
  'spit',
  'pool',
  'liar',
  'parts',
  'mug',
  'nap',
  'now',
  'ten',
];

const _plainWords = [
  'chair',
  'table',
  'plant',
  'cloud',
  'river',
  'house',
  'music',
  'lemon',
  'apple',
  'horse',
  'green',
  'bread',
  'light',
  'train',
  'money',
  'sugar',
  'paper',
  'glass',
  'happy',
  'bird',
  'fish',
  'tree',
  'lamp',
  'milk',
  'cake',
  'ring',
  'sand',
  'book',
  'coat',
  'hand',
  'frog',
  'bowl',
  'chalk',
  'plum',
  'desk',
];

Puzzle backwardsWords(Random r, int l) {
  final w = pick(r, semordnilaps);
  return Puzzle(
    question: 'Which word becomes another word when read backwards?',
    answer: choices(r, w, shuffled(r, _plainWords)),
    explanation: '$w ↔ ${w.split('').reversed.join()}',
  );
}

/// Each step changes exactly one letter (checked by tests).
const ladders = [
  ['CAT', 'COT', 'DOT', 'DOG'],
  ['COLD', 'CORD', 'WORD', 'WARD', 'WARM'],
  ['HEAD', 'HEAL', 'TEAL', 'TELL', 'TALL', 'TAIL'],
  ['HAND', 'HARD', 'CARD', 'CART', 'PART'],
  ['RAIN', 'PAIN', 'PAIL', 'MAIL', 'MALL'],
  ['SAND', 'BAND', 'BEND', 'BENT', 'BEST'],
  ['LAKE', 'LIKE', 'LINE', 'MINE', 'MIND'],
  ['FIRE', 'FIVE', 'HIVE', 'HIDE', 'SIDE'],
  ['GAME', 'GATE', 'LATE', 'LANE', 'LINE'],
  ['DARK', 'BARK', 'BARN', 'BURN', 'TURN'],
  ['MORE', 'MOLE', 'MILE', 'MILK'],
  ['SHIP', 'SHOP', 'SHOT', 'SOOT'],
  ['BOOK', 'LOOK', 'LOCK', 'LICK'],
  ['FISH', 'DISH', 'DASH', 'CASH', 'CAST'],
  ['WORK', 'WORE', 'WIRE', 'WISE', 'RISE'],
  ['PIG', 'PIT', 'POT', 'HOT', 'HAT'],
  ['SUN', 'BUN', 'BAN', 'BAT', 'CAT'],
  ['BEAR', 'BEAT', 'BOAT', 'COAT', 'COST'],
  ['ROSE', 'NOSE', 'NOTE', 'VOTE'],
  ['STAR', 'SOAR', 'SOAP', 'SLAP', 'SLIP'],
];

int letterDiff(String a, String b) {
  if (a.length != b.length) return 99;
  var d = 0;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) d++;
  }
  return d;
}

Puzzle wordLadder(Random r, int l) {
  final ladder = pick(r, ladders);
  final hole = ri(r, 1, ladder.length - 2);
  final before = ladder[hole - 1], after = ladder[hole + 1];
  final pool = {
    for (final x in ladders)
      for (final w in x)
        if (w.length == before.length &&
            !(letterDiff(w, before) == 1 && letterDiff(w, after) == 1))
          w,
  };
  final shown = [
    for (var i = 0; i < ladder.length; i++) i == hole ? '?' : ladder[i],
  ];
  return Puzzle(
    question: shown.join('  →  '),
    instruction: 'Each step changes one letter',
    answer: choices(r, ladder[hole], shuffled(r, pool)),
  );
}

Puzzle wordHunt(Random r, int l) {
  const letters = 'ABCDEFGHIJKLMNOPRSTUVWY';
  final pool = [
    for (final w in nouns)
      if (w.length >= 4 && w.length <= 6) w.toUpperCase(),
  ];
  for (;;) {
    final options = shuffled(r, pool).take(4).toList();
    final target = options.first;
    final backwards = l >= 3 && r.nextBool();
    final hidden = backwards ? target.split('').reversed.join() : target;
    final len = 10 + l * 2;
    final pos = r.nextInt(len - hidden.length + 1);
    final pad = List.generate(
      len - hidden.length,
      (_) => letters[r.nextInt(letters.length)],
    ).join();
    final line = pad.substring(0, pos) + hidden + pad.substring(pos);
    bool appears(String w) =>
        line.contains(w) ||
        (l >= 3 && line.contains(w.split('').reversed.join()));
    if (options.skip(1).any(appears)) continue;
    return Puzzle(
      question: line.split('').join(' '),
      instruction: backwards
          ? 'Which word is hidden (maybe backwards)?'
          : 'Which word is hidden in the letters?',
      answer: choices(r, target, options.skip(1)),
    );
  }
}

/// Animals hidden across word boundaries (checked by tests).
const hiddenAnimalItems = [
  ('Is that a big oat?', 'GOAT'),
  ('She came late again.', 'CAMEL'),
  ('Do good work.', 'DOG'),
  ('Big nuts are tasty.', 'GNU'),
  ('The cab at the corner is free.', 'BAT'),
  ('Cool, I only want one.', 'LION'),
  ('Leave the map entirely.', 'APE'),
  ('Somehow Lisa knew.', 'OWL'),
  ("Grab Earl's coat.", 'BEAR'),
  ('Was Pamela at home?', 'WASP'),
  ('Help Igor carry it.', 'PIG'),
  ('I saw Mo use the car.', 'MOUSE'),
  ("Hide Erin's gift.", 'DEER'),
  ('The car at the end is mine.', 'RAT'),
];

const hiddenAnimalDistractors = [
  'COW',
  'FOX',
  'HORSE',
  'SHEEP',
  'TIGER',
  'ZEBRA',
  'DUCK',
  'MOLE',
  'HEN',
  'EEL',
  'YAK',
  'ELK',
];

Puzzle hiddenAnimals(Random r, int l) {
  final item = pick(r, hiddenAnimalItems);
  final joined = item.$1.toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
  return Puzzle(
    question: item.$1,
    instruction: 'An animal hides across the words',
    answer: choices(
      r,
      item.$2,
      shuffled(r, hiddenAnimalDistractors.where((d) => !joined.contains(d))),
    ),
  );
}

String skeleton(String w) => w.toUpperCase().replaceAll(RegExp('[AEIOU]'), '');

Puzzle vowelless(Random r, int l) {
  final minLen = 4 + l;
  final pool = [
    for (final w in nouns)
      if (w.length >= min(minLen, 7)) w,
  ];
  final w = pick(r, pool);
  final sk = skeleton(w);
  final distractors = shuffled(
    r,
    nouns.where((x) => skeleton(x) != sk && x[0] == w[0]),
  )..addAll(shuffled(r, nouns.where((x) => skeleton(x) != sk)));
  return Puzzle(
    question: sk.split('').join(' '),
    instruction: 'The vowels are missing. Which word is it?',
    answer: choices(r, w, distractors),
  );
}

Puzzle dictionaryOrder(Random r, int l) {
  final words = shuffled(r, nouns).take(4).toList();
  final sorted = [...words]..sort();
  final pos = l <= 2 ? pick(r, [0, 3]) : r.nextInt(4);
  final ask = switch (pos) {
    0 => 'Which comes first in the dictionary?',
    3 => 'Which comes last in the dictionary?',
    _ => 'Which comes ${ordinal(pos + 1)} in the dictionary?',
  };
  return Puzzle(
    question: ask,
    answer: ChoiceAnswer(words, words.indexOf(sorted[pos])),
    explanation: sorted.join(' · '),
  );
}

Puzzle belongsTogether(Random r, int l) {
  final cats = shuffled(r, categories.keys);
  final group = shuffled(r, categories[cats[0]]!).take(4).toList();
  final others = [for (final c in cats.skip(1)) ...categories[c]!];
  return Puzzle(
    question: group.take(3).join(',  '),
    instruction: 'Which word belongs with these?',
    answer: choices(r, group[3], shuffled(r, others)),
    explanation: 'They are all ${cats[0]}',
  );
}
