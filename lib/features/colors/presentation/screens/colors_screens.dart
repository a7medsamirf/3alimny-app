import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/color_item.dart';

/// شبكة الألوان الاثنا عشر: كارت أبيض فيه مربّع اللون واسمه.
class ColorsScreen extends ConsumerWidget {
  const ColorsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 2,
      ScreenSize.medium => 3,
      ScreenSize.expanded => 4,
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
                              'الألوان',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '١٢ لون بالاسم والصوت',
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
                    itemCount: appColors.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.3,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final ColorItem color = appColors[index];
                      return BrutalButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ColorCardScreen(index: index),
                          ),
                        ),
                        color: AppColors.paper,
                        radius: 20,
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Color(color.hex),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.ink,
                                    width: 3,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              color.name,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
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

/// كارت اللون: الشاشة كلها بلون واحد كبير، والاسم فوقه بلون مقروء.
class ColorCardScreen extends ConsumerStatefulWidget {
  const ColorCardScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<ColorCardScreen> createState() => _ColorCardScreenState();
}

class _ColorCardScreenState extends ConsumerState<ColorCardScreen> {
  late int _index = widget.index;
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
    final ColorItem color = appColors[_index];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _audio?.play(color.audio);
    });
  }

  void _step(int next) {
    if (next < 0 || next >= appColors.length) return;
    setState(() => _index = next);
    _announce();
  }

  @override
  Widget build(BuildContext context) {
    final ColorItem color = appColors[_index];
    final Color fg = Color(color.textHex);
    final bool hasPrev = _index > 0;
    final bool hasNext = _index < appColors.length - 1;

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
                          'لون ${color.name}',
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
                    onPressed: () => _audio?.play(color.audio),
                    color: Color(color.hex),
                    radius: 22,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Column(
                      children: <Widget>[
                        Text(
                          color.name,
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            color: fg,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Pill(text: '🔊 دوس تسمع'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Color(color.hex),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.ink, width: 3),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            color.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        SpeakerPill(clip: color.audio),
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
                  const SizedBox(height: 10),
                  Center(
                    // العدّاد بالكلام العربي («١ من ١٢») عشان مفيش لبس في اتجاه الأرقام
                    child: Text(
                      '${arabicNumber(_index + 1)} من ${arabicNumber(appColors.length)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Color(0x8014224A),
                    ),
                  ),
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
