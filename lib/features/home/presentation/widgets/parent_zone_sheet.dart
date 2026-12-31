import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_router.dart';
import '../../../../core/widgets/welcome_child_dialog.dart';
import '../../../child_profile/domain/models/child_profile.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';

/// لوحة الآباء (تُفتح بعد اجتياز بوابة الوالدين فقط).
///
/// تجمع ما يخص ولي الأمر: تعديل ملف الطفل، إدارة الاشتراك، حذف البيانات.
/// الوصول إليها من الشاشة الرئيسية يمر دائمًا عبر `ParentalGateDialog`.
class ParentZoneSheet extends ConsumerWidget {
  const ParentZoneSheet({super.key});

  /// يعرض اللوحة كـ bottom sheet.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (BuildContext context) => const ParentZoneSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ChildProfile profile = ref.watch(childProfileProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('منطقة الآباء', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(
              'هذه الخيارات محمية ببوابة حسابية.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_note_rounded),
              title: const Text('تعديل ملف الطفل'),
              subtitle: Text('${profile.name} • ${profile.age} سنة'),
              onTap: () async {
                final ChildProfileDraft? draft = await WelcomeChildDialog.show(
                  context,
                  initialName: profile.name,
                  initialAge: profile.age,
                  isEditing: true,
                );
                if (draft == null) return;
                await ref
                    .read(childProfileProvider.notifier)
                    .createProfile(name: draft.name, age: draft.age);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.workspace_premium_rounded),
              title: const Text('الاشتراك وإزالة الإعلانات'),
              subtitle: const Text('إدارة النسخة المدفوعة'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(AppRouter.subscriptionRoute);
              },
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('الخصوصية وبيانات الطفل'),
              subtitle: const Text('كل البيانات محفوظة على هذا الجهاز فقط'),
              onTap: () => _showPrivacyInfo(context),
            ),
            const Divider(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.delete_forever_rounded,
                  color: theme.colorScheme.error),
              title: Text(
                'حذف بيانات الطفل',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              subtitle: const Text('يمسح الاسم والعمر والإعدادات من الجهاز'),
              onTap: () => _confirmDelete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  void _showPrivacyInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        icon: const Icon(Icons.privacy_tip_outlined),
        title: const Text('الخصوصية'),
        content: const Text(
          'اسم الطفل وعمره ومستوى الصعوبة تُحفظ على هذا الجهاز فقط باستخدام '
          'التخزين المحلي، ولا تُرسل إلى أي سيرفر. لا حسابات ولا تسجيل دخول.\n\n'
          'الإعلانات مصنّفة G ومحتوى موجّه للأطفال، وتُخفى بالكامل مع الاشتراك.',
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('فهمت'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('حذف بيانات الطفل؟'),
        content: const Text(
          'سيُمسح الاسم والعمر ومستوى الصعوبة، ويعود التطبيق إلى شاشة الترحيب.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(childProfileProvider.notifier).deleteProfile();
    if (context.mounted) Navigator.of(context).pop();
  }
}
