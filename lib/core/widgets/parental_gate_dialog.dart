import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// بوابة الوالدين: مسألة حسابية بسيطة تحمي المناطق الحساسة.
///
/// تُستخدم قبل شاشة الاشتراك، وأي رابط خارجي، وأي إجراء مالي أو إعدادات
/// متقدمة. الهدف أن يحلّها الكبار بسهولة ويعجز عنها الطفل الصغير، وهذا ما
/// تتوقعه سياسة العائلات في Google Play عند توجيه المستخدم إلى محتوى تجاري
/// أو إلى خارج التطبيق.
///
/// الاستخدام:
/// ```dart
/// final bool ok = await ParentalGateDialog.show(context);
/// if (!ok) return;
/// ```
class ParentalGateDialog extends StatefulWidget {
  const ParentalGateDialog({super.key, this.title, this.message, this.random});

  /// عنوان مخصص (افتراضي: "منطقة الآباء").
  final String? title;

  /// نص توضيحي مخصص.
  final String? message;

  /// مصدر عشوائي اختياري لتثبيت المسألة في الاختبارات.
  final Random? random;

  /// يعرض البوابة ويُرجع `true` إذا حلّ المستخدم المسألة بشكل صحيح.
  static Future<bool> show(
    BuildContext context, {
    String? title,
    String? message,
  }) async {
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) =>
          ParentalGateDialog(title: title, message: message),
    );
    return result ?? false;
  }

  @override
  State<ParentalGateDialog> createState() => _ParentalGateDialogState();
}

class _ParentalGateDialogState extends State<ParentalGateDialog> {
  late final TextEditingController _controller;
  late final int _left;
  late final int _right;
  bool _hasError = false;
  int _attempts = 0;

  int get _answer => _left + _right;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    final Random random = widget.random ?? Random();
    // عددان من خانتين: مجموع في حدود 40–99، سهل للبالغ وليس للطفل الصغير.
    _left = 11 + random.nextInt(39);
    _right = 11 + random.nextInt(39);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final int? value = int.tryParse(_controller.text.trim());
    if (value == _answer) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _hasError = true;
      _attempts++;
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      icon: Icon(Icons.lock_outline_rounded, color: theme.colorScheme.primary),
      title: Text(widget.title ?? 'منطقة الآباء'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.message ??
                'هذا الجزء مخصص للآباء. لحل المسألة التالية للمتابعة:',
            style: theme.textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // المسألة بأرقام لاتينية لأن لوحة المفاتيح الرقمية تُدخلها كذلك.
          Text(
            '$_left + $_right = ?',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              letterSpacing: 2,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            autofocus: true,
            style: theme.textTheme.titleLarge,
            decoration: InputDecoration(
              hintText: 'الإجابة',
              errorText: _hasError ? 'إجابة غير صحيحة، حاول مرة أخرى' : null,
            ),
            onSubmitted: (_) => _submit(),
          ),
          if (_attempts >= 3) ...<Widget>[
            const SizedBox(height: 12),
            Text(
              'تلميح: اجمع العددين معًا. هذه البوابة تمنع الأطفال من الوصول '
              'إلى الإعدادات أو الشراء.',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
          child: const Text('متابعة'),
        ),
      ],
    );
  }
}
