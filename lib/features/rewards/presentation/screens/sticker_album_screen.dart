import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../domain/sticker.dart';
import '../providers/stickers_seen_provider.dart';

/// ألبوم الستيكرات: المفتوح ملوّن، والمقفول بيقول ناقصه إيه.
class StickerAlbumScreen extends ConsumerStatefulWidget {
  const StickerAlbumScreen({super.key});

  @override
  ConsumerState<StickerAlbumScreen> createState() => _StickerAlbumScreenState();
}

class _StickerAlbumScreenState extends ConsumerState<StickerAlbumScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(stickersSeenProvider.notifier).markAllSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final GamesProgress progress = ref.watch(gamesProgressProvider);
    final int opened = unlockedStickers(progress).length;
    final double ratio = stickers.isEmpty ? 0 : opened / stickers.length;
    final int columns = context.isCompact ? 3 : 4;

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
                              'ألبوم الستيكرات',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'كل ستيكر بيفتح لما تخلّص حاجة',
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
                  const SizedBox(height: 12),
                  BrutalCard(
                    color: AppColors.cream,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: <Widget>[
                        Text(
                          'فتحت ${arabicNumber(opened)} من ${arabicNumber(stickers.length)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: double.infinity,
                            height: 12,
                            decoration: BoxDecoration(
                              color: AppColors.paper,
                              border: Border.all(color: AppColors.ink, width: 2.5),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: FractionallySizedBox(
                              alignment: AlignmentDirectional.centerStart,
                              widthFactor: ratio.clamp(0.0, 1.0),
                              child: Container(color: AppColors.leaf),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: stickers.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.86,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final Sticker sticker = stickers[index];
                      final bool isOpen = sticker.isUnlocked(progress);
                      return BrutalButton(
                        onPressed: () {
                          if (isOpen) {
                            ref.read(clipAudioProvider).play('feedback/praise-1');
                          } else {
                            ref.read(clipAudioProvider).play('ui/tap');
                          }
                        },
                        color: isOpen ? Color(sticker.color) : AppColors.paper,
                        radius: 18,
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              isOpen ? sticker.emoji : '🔒',
                              style: TextStyle(
                                fontSize: 26,
                                color: isOpen ? null : const Color(0x5514224A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isOpen ? sticker.name : sticker.hint(progress),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: isOpen
                                    ? AppColors.ink
                                    : const Color(0x9914224A),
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
