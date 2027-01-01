import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/arabic_content.dart';

/// شاشة المدود: ستة حروف بالمد بالألف والواو والياء.
class ArabicMaddScreen extends ConsumerWidget {
  const ArabicMaddScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int columns = context.isCompact ? 2 : 3;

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
                              'المد',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '٦ حروف بالمد',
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
                    itemCount: maddItems.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.25,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final MaddItem item = maddItems[index];
                      return BrutalButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => MaddDetailScreen(index: index),
                          ),
                        ),
                        color: AppColors.grape,
                        radius: 20,
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              item.forms.join(' · '),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'مد حرف ${item.letter}',
                              style: const TextStyle(
                                fontSize: 12,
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

/// شاشة المد: الأشكال التلاتة مع صوت واحد بيقرأهم.
class MaddDetailScreen extends ConsumerStatefulWidget {
  const MaddDetailScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<MaddDetailScreen> createState() => _MaddDetailScreenState();
}

class _MaddDetailScreenState extends ConsumerState<MaddDetailScreen> {
  late final MaddItem _item = maddItems[widget.index];

  /// نحفظ الخدمة في حقل: استخدام `ref` داخل `dispose` غير آمن في Riverpod.
  ClipAudioService? _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _audio?.play(_item.audio);
    });
  }

  @override
  void dispose() {
    _audio?.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const List<String> labels = <String>['بالألف', 'بالواو', 'بالياء'];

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
                          'مد حرف ${_item.letter}',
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
                  for (int i = 0; i < _item.forms.length; i++) ...<Widget>[
                    BrutalCard(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  _item.forms[i],
                                  maxLines: 1,
                                  softWrap: false,
                                  style: const TextStyle(
                                    fontFamily: 'AppGlyph',
                                    fontSize: 46,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            labels[i],
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                              color: Color(0x9914224A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 6),
                  Center(
                    child: SpeakerPill(clip: _item.audio, label: 'اسمع التلاتة'),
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
