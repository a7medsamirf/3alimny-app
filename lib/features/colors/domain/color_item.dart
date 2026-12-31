/// الألوان الاثنا عشر — منقولة من علّمني (src/data/curriculum.js).
library;

/// لون واحد: اسمه، قيمته، لون النص المناسب فوقه، وصوت اسمه.
class ColorItem {
  const ColorItem({
    required this.key,
    required this.name,
    required this.hex,
    required this.textHex,
    required this.audio,
  });

  final String key;
  final String name;

  /// قيمة اللون نفسه (ARGB).
  final int hex;

  /// لون النص اللي يبان فوق اللون (أبيض أو كحلي).
  final int textHex;

  /// اسم ملف الصوت داخل assets/audio، مثال: colors/color-ahmar.
  final String audio;
}

/// الألوان بالترتيب اللي بيظهر بيه في المنهج.
const List<ColorItem> appColors = <ColorItem>[
  ColorItem(key: 'ahmar', name: 'أحمر', hex: 0xFFE23B3B, textHex: 0xFFFFFFFF, audio: 'colors/color-ahmar'),
  ColorItem(key: 'azraq', name: 'أزرق', hex: 0xFF2F6FE0, textHex: 0xFFFFFFFF, audio: 'colors/color-azraq'),
  ColorItem(key: 'asfar', name: 'أصفر', hex: 0xFFF5C518, textHex: 0xFF14224A, audio: 'colors/color-asfar'),
  ColorItem(key: 'akhdar', name: 'أخضر', hex: 0xFF21A55B, textHex: 0xFFFFFFFF, audio: 'colors/color-akhdar'),
  ColorItem(key: 'burtuqali', name: 'برتقالي', hex: 0xFFF08A24, textHex: 0xFF14224A, audio: 'colors/color-burtuqali'),
  ColorItem(key: 'banafsagi', name: 'بنفسجي', hex: 0xFF8B5CF6, textHex: 0xFFFFFFFF, audio: 'colors/color-banafsagi'),
  ColorItem(key: 'wardi', name: 'وردي', hex: 0xFFF06BA8, textHex: 0xFF14224A, audio: 'colors/color-wardi'),
  ColorItem(key: 'bunni', name: 'بني', hex: 0xFF8B5A2B, textHex: 0xFFFFFFFF, audio: 'colors/color-bunni'),
  ColorItem(key: 'aswad', name: 'أسود', hex: 0xFF14224A, textHex: 0xFFFFFFFF, audio: 'colors/color-aswad'),
  ColorItem(key: 'abyad', name: 'أبيض', hex: 0xFFFFFFFF, textHex: 0xFF14224A, audio: 'colors/color-abyad'),
  ColorItem(key: 'rumadi', name: 'رمادي', hex: 0xFF9AA3AE, textHex: 0xFF14224A, audio: 'colors/color-rumadi'),
  ColorItem(key: 'samawi', name: 'سماوي', hex: 0xFF7FD3F7, textHex: 0xFF14224A, audio: 'colors/color-samawi'),
];
