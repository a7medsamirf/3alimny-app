import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/animal.dart';

/// شبكة الحيوانات: كل حيوان بكارت، مع فلتر المزرعة/البرية.
class AnimalsScreen extends ConsumerStatefulWidget {
  const AnimalsScreen({super.key});

  @override
  ConsumerState<AnimalsScreen> createState() => _AnimalsScreenState();
}

class _AnimalsScreenState extends ConsumerState<AnimalsScreen> {
  /// `all` أو `farm` أو `wild`.
  String _filter = 'all';

  List<Animal> get _visible => switch (_filter) {
        'farm' => animals.where((Animal a) => a.isFarm).toList(growable: false),
        'wild' => animals.where((Animal a) => !a.isFarm).toList(growable: false),
        _ => animals,
      };

  @override
  Widget build(BuildContext context) {
    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 2,
      ScreenSize.medium => 3,
      ScreenSize.expanded => 4,
    };
    final List<Animal> visible = _visible;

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
                              'الحيوانات',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '٢٢ حيوان بالاسم والصوت',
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
                  Row(
                    children: <Widget>[
                      _FilterChip(
                        label: 'الكل',
                        selected: _filter == 'all',
                        onTap: () => setState(() => _filter = 'all'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'المزرعة',
                        selected: _filter == 'farm',
                        onTap: () => setState(() => _filter = 'farm'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'البرية',
                        selected: _filter == 'wild',
                        onTap: () => setState(() => _filter = 'wild'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: visible.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.45,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final Animal animal = visible[index];
                      return BrutalButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AnimalCardScreen(animal: animal),
                          ),
                        ),
                        color: AppColors.paper,
                        radius: 20,
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: Center(
                                child: Text(
                                  animal.emoji,
                                  style: const TextStyle(fontSize: 40),
                                ),
                              ),
                            ),
                            Text(
                              animal.name,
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: selected ? AppColors.sun : AppColors.paper,
      radius: 999,
      shadows: AppShadows.hardSm,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// كارت الحيوان: الإيموجي الكبير + الاسم + صوت الاسم + صوت الحيوان لو موجود.
class AnimalCardScreen extends ConsumerStatefulWidget {
  const AnimalCardScreen({super.key, required this.animal});

  final Animal animal;

  @override
  ConsumerState<AnimalCardScreen> createState() => _AnimalCardScreenState();
}

class _AnimalCardScreenState extends ConsumerState<AnimalCardScreen> {
  ClipAudioService? _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _audio?.play(widget.animal.audio);
    });
  }

  @override
  void dispose() {
    _audio?.stop();
    super.dispose();
  }

  void _step(int delta) {
    final int index =
        animals.indexWhere((Animal a) => a.slug == widget.animal.slug);
    final int next = index + delta;
    if (next < 0 || next >= animals.length) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => AnimalCardScreen(animal: animals[next]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Animal animal = widget.animal;
    final int index =
        animals.indexWhere((Animal a) => a.slug == animal.slug);
    final bool hasPrev = index > 0;
    final bool hasNext = index >= 0 && index < animals.length - 1;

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
                          animal.name,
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
                    onPressed: () => _audio?.play(animal.audio),
                    color: AppColors.sun,
                    radius: 22,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: <Widget>[
                        Text(animal.emoji, style: const TextStyle(fontSize: 76)),
                        const SizedBox(height: 6),
                        Text(
                          animal.name,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Pill(text: '🔊 دوس تسمع'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (animal.sound != null)
                    BrutalButton(
                      onPressed: () => _audio?.play(animal.sound!),
                      color: AppColors.leaf,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        '🎧 صوت ${animal.name}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    )
                  else
                    BrutalCard(
                      color: AppColors.cream,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Text(
                        'صوت ${animal.name} لسه مش مسجّل عندنا',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0x9914224A),
                        ),
                      ),
                    ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BrutalButton(
                          onPressed: hasPrev ? () => _step(-1) : null,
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
                          onPressed: hasNext ? () => _step(1) : null,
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
                      '${arabicNumber(index + 1)} من ${arabicNumber(animals.length)}',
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
