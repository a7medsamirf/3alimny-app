import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../domain/difficulty_level.dart';

/// بيانات مبدئية يعيدها حوار الترحيب.
class ChildProfileDraft {
  const ChildProfileDraft({required this.name, required this.age});

  final String name;
  final int age;
}

/// نافذة الترحيب عند أول تشغيل: اسم الطفل وعمره (3–12).
///
/// البيانات تُحفظ محليًا فقط. الحوار يعرض أيضًا المستوى المقترح من العمر
/// قبل الحفظ، ليعرف ولي الأمر ما سيحصل عليه الطفل، ويمكن تعديله لاحقًا
/// من الشاشة الرئيسية.
class WelcomeChildDialog extends StatefulWidget {
  const WelcomeChildDialog({
    super.key,
    this.initialName = '',
    this.initialAge = 6,
    this.isEditing = false,
  });

  final String initialName;
  final int initialAge;

  /// عند التعديل من الإعدادات نغيّر النصوص قليلًا.
  final bool isEditing;

  /// يعرض الحوار ويُرجع البيانات، أو `null` عند الإلغاء.
  static Future<ChildProfileDraft?> show(
    BuildContext context, {
    String initialName = '',
    int initialAge = 6,
    bool isEditing = false,
    bool barrierDismissible = true,
  }) {
    return showDialog<ChildProfileDraft>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) => WelcomeChildDialog(
        initialName: initialName,
        initialAge: initialAge,
        isEditing: isEditing,
      ),
    );
  }

  @override
  State<WelcomeChildDialog> createState() => _WelcomeChildDialogState();
}

class _WelcomeChildDialogState extends State<WelcomeChildDialog> {
  late final TextEditingController _nameController;
  late int _age;
  bool _showNameError = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _age = widget.initialAge.clamp(
      AppConstants.minChildAge,
      AppConstants.maxChildAge,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  DifficultyLevel get _suggestedLevel => DifficultyLevel.forAge(_age);

  void _submit() {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _showNameError = true);
      return;
    }
    Navigator.of(context).pop(ChildProfileDraft(name: name, age: _age));
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return AlertDialog(
      icon: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.child_care_rounded,
          size: 40,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(widget.isEditing ? 'تعديل ملف الطفل' : 'أهلًا بك!'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              widget.isEditing
                  ? 'عدّل الاسم أو العمر، وسيتحدّث محتوى الأقسام تلقائيًا.'
                  : 'أدخل اسم طفلك واختر عمره لنضبط مستوى المحتوى المناسب. '
                      'كل البيانات تُحفظ على هذا الجهاز فقط.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              autofocus: true,
              textInputAction: TextInputAction.done,
              maxLength: 20,
              decoration: InputDecoration(
                labelText: 'اسم الطفل',
                hintText: 'مثال: يوسف',
                prefixIcon: const Icon(Icons.person_outline_rounded),
                errorText: _showNameError ? 'اكتب اسم الطفل أولًا' : null,
              ),
              onChanged: (_) {
                if (_showNameError) setState(() => _showNameError = false);
              },
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('العمر', style: theme.textTheme.titleMedium),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int age = AppConstants.minChildAge;
                    age <= AppConstants.maxChildAge;
                    age++)
                  ChoiceChip(
                    label: Text('$age'),
                    selected: _age == age,
                    onSelected: (_) => setState(() => _age = age),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: <Widget>[
                  Icon(Icons.auto_awesome_rounded,
                      color: theme.colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'المستوى المقترح: ${_suggestedLevel.labelAr} '
                      '(${_suggestedLevel.ageRangeAr})',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        if (widget.isEditing)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(minimumSize: const Size(140, 48)),
          child: Text(widget.isEditing ? 'حفظ' : 'يلا نبدأ'),
        ),
      ],
    );
  }
}
