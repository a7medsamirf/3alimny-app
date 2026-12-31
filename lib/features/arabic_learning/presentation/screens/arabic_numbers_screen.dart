import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/arabic_content.dart';

/// شبكة الأرقام من صفر لعشرين.
class ArabicNumbersScreen extends ConsumerWidget {
  const ArabicNumbersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 4,
      ScreenSize.medium => 6,
      ScreenSize.expanded => 8,
    };

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.horizontalPadding,
            vertical: 12,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'الأرقام',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'من صفر لعشرين',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0x9914224A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: arabicNumbers.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.92,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final ArabicNumber item = arabicNumbers[index];
                      return BrutalButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => NumberDetailScreen(index: index),
                          ),
                        ),
                        color: item.value <= 10 ? AppColors.aqua : AppColors.leaf,
                        radius: 18,
                        padding: const EdgeInsets.all(6),
                        shadows: const <BoxShadow>[
                          BoxShadow(
                            color: Color(0x2914224A),
                            offset: Offset(0, 6),
                            blurRadius: 14,
                          ),
                        ],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              arabicNumber(item.value),
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            FittedBox(
                              child: Text(
                                item.word,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// شاشة الرقم: الرقم كبير + كلمته + عدّ بالرموز.
class NumberDetailScreen extends ConsumerStatefulWidget {
  const NumberDetailScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<NumberDetailScreen> createState() => _NumberDetailScreenState();
}

class _NumberDetailScreenState extends ConsumerState<NumberDetailScreen> {
  late int _index = widget.index;

  /// نحفظ الخدمة في حقل: استخدام `ref` داخل `dispose` غير آمن في Riverpod.
  ClipAudioService? _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
    _announce();
  }

  @override
  void dispose() {
    _audio?.stop();
    super.dispose();
  }

  void _announce() {
    final ArabicNumber item = arabicNumbers[_index];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _audio?.play(item.audio);
    });
  }

  void _step(int next) {
    if (next < 0 || next >= arabicNumbers.length) return;
    setState(() => _index = next);
    _announce();
  }

  @override
  Widget build(BuildContext context) {
    final ArabicNumber item = arabicNumbers[_index];
    final String emoji = countEmojis[_index % countEmojis.length];
    final bool hasPrev = _index > 0;
    final bool hasNext = _index < arabicNumbers.length - 1;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.horizontalPadding,
            vertical: 12,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'رقم ${arabicNumber(item.value)}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BrutalButton(
                    onPressed: () => _audio?.play(item.audio),
                    color: AppColors.aqua,
                    radius: 22,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          arabicNumber(item.value),
                          style: const TextStyle(
                            fontSize: 82,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            border:
                                Border.all(color: AppColors.ink, width: 2.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            arabicNumber(item.value),
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            item.word,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        SpeakerPill(clip: item.audio),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    color: AppColors.cream,
                    child: Column(
                      children: <Widget>[
                        Text(
                          item.value == 0
                              ? 'مفيش حاجة خالص — ده الصفر'
                              : 'عدّ معايا 👇',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 4,
                          runSpacing: 4,
                          children: <Widget>[
                            for (int i = 0; i < item.value; i++)
                              Text(emoji, style: const TextStyle(fontSize: 26)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BrutalButton(
                          onPressed: hasPrev ? () => _step(_index - 1) : null,
                          shadows: AppShadows.hardSm,
                          child: const Text(
                            '→ اللي قبله',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalButton(
                          onPressed: hasNext ? () => _step(_index + 1) : null,
                          shadows: AppShadows.hardSm,
                          child: const Text(
                            'اللي بعده ←',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
