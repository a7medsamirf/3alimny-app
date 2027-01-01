import 'package:material_ui/material_ui.dart';

import '../utils/arabic_digits.dart';

/// رقم عربي هندي بحجم واحد، والصفر بيت رسمه دايرة مش حرف.
///
/// الخط المرفق مع التطبيق (NotoSansArabic-Bold) بيرسم «٠» على شكل معيّن ◆،
/// والطفل لازم يشوف النقطة اللي بيعرفها. فالرقم بيترسم جزء جزء: الصفر دايرة
/// والبقية حروف، وكلهم بنفس الحجم واللون.
class ArabicNumeral extends StatelessWidget {
  const ArabicNumeral(
    this.value, {
    super.key,
    required this.fontSize,
    required this.color,
    this.height = 1.1,
  });

  final Object value;
  final double fontSize;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final String text = arabicNumber(value);
    final double dot = fontSize * 0.26;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: fontSize * height,
        child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          for (final String char in text.split(''))
            if (char == '٠')
              Container(
                width: dot,
                height: dot,
                margin: EdgeInsets.symmetric(horizontal: fontSize * 0.06),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              )
            else
              Text(
                char,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w900,
                  color: color,
                  height: height,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
