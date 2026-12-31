/// تحويل الأرقام إلى الأرقام العربية الهندية (٠١٢٣٤٥٦٧٨٩).
///
/// التطبيق عربي بالكامل، فكل رقم يظهر في الواجهة يتحوّل من هنا بدل كتابة
/// الأرقام الغربية في النصوص.
const List<String> _arabicDigits = <String>[
  '٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩',
];

/// رقم واحد أو أكثر بالأرقام العربية.
String arabicNumber(Object value) {
  final String text = value.toString();
  final StringBuffer buffer = StringBuffer();
  for (final String char in text.split('')) {
    final int? digit = int.tryParse(char);
    buffer.write(digit == null ? char : _arabicDigits[digit]);
  }
  return buffer.toString();
}
