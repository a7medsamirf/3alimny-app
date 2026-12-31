/// بطاقة phonics: حرف + كلمة تبدأ به + جملة بسيطة للمستويات الأعلى.
class PhonicsItem {
  const PhonicsItem({
    required this.letter,
    required this.word,
    required this.emoji,
    required this.sentence,
  });

  final String letter;
  final String word;
  final String emoji;

  /// جملة قصيرة تُعرض في المستويين المتوسط والصعب.
  final String sentence;
}

/// محتوى Phonics: الحروف الإنجليزية الستة والعشرون.
///
/// الشاشة تعرض العدد المناسب من القائمة بحسب مستوى الصعوبة، وتضيف الجملة
/// الكاملة بدءًا من المستوى المتوسط.
const List<PhonicsItem> phonicsItems = <PhonicsItem>[
  PhonicsItem(letter: 'A', word: 'Apple', emoji: '🍎', sentence: 'An apple is red.'),
  PhonicsItem(letter: 'B', word: 'Ball', emoji: '⚽', sentence: 'I play with a ball.'),
  PhonicsItem(letter: 'C', word: 'Cat', emoji: '🐱', sentence: 'The cat is small.'),
  PhonicsItem(letter: 'D', word: 'Dog', emoji: '🐶', sentence: 'My dog can run.'),
  PhonicsItem(letter: 'E', word: 'Egg', emoji: '🥚', sentence: 'I eat an egg.'),
  PhonicsItem(letter: 'F', word: 'Fish', emoji: '🐟', sentence: 'The fish can swim.'),
  PhonicsItem(letter: 'G', word: 'Grapes', emoji: '🍇', sentence: 'Grapes are sweet.'),
  PhonicsItem(letter: 'H', word: 'Hat', emoji: '🎩', sentence: 'This is my hat.'),
  PhonicsItem(letter: 'I', word: 'Ice', emoji: '🧊', sentence: 'Ice is cold.'),
  PhonicsItem(letter: 'J', word: 'Juice', emoji: '🧃', sentence: 'I like juice.'),
  PhonicsItem(letter: 'K', word: 'Kite', emoji: '🪁', sentence: 'The kite flies high.'),
  PhonicsItem(letter: 'L', word: 'Lion', emoji: '🦁', sentence: 'The lion is big.'),
  PhonicsItem(letter: 'M', word: 'Moon', emoji: '🌙', sentence: 'The moon is bright.'),
  PhonicsItem(letter: 'N', word: 'Nest', emoji: '🪹', sentence: 'A bird lives in a nest.'),
  PhonicsItem(letter: 'O', word: 'Orange', emoji: '🍊', sentence: 'An orange is round.'),
  PhonicsItem(letter: 'P', word: 'Panda', emoji: '🐼', sentence: 'The panda eats leaves.'),
  PhonicsItem(letter: 'Q', word: 'Queen', emoji: '👑', sentence: 'The queen is kind.'),
  PhonicsItem(letter: 'R', word: 'Rabbit', emoji: '🐰', sentence: 'The rabbit can jump.'),
  PhonicsItem(letter: 'S', word: 'Sun', emoji: '☀️', sentence: 'The sun is hot.'),
  PhonicsItem(letter: 'T', word: 'Tiger', emoji: '🐯', sentence: 'The tiger is fast.'),
  PhonicsItem(letter: 'U', word: 'Umbrella', emoji: '☂️', sentence: 'I have an umbrella.'),
  PhonicsItem(letter: 'V', word: 'Van', emoji: '🚐', sentence: 'The van is blue.'),
  PhonicsItem(letter: 'W', word: 'Whale', emoji: '🐳', sentence: 'The whale is huge.'),
  PhonicsItem(letter: 'X', word: 'Box', emoji: '📦', sentence: 'A fox is in the box.'),
  PhonicsItem(letter: 'Y', word: 'Yo-yo', emoji: '🪀', sentence: 'The yo-yo goes up and down.'),
  PhonicsItem(letter: 'Z', word: 'Zebra', emoji: '🦓', sentence: 'The zebra has stripes.'),
];
