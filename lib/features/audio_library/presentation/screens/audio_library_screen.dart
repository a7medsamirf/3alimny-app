import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/audio_clip.dart';

/// مكتبة الصوت: كل مقطع مسجّل في التطبيق في مكان واحد، مجموعة مجموعة،
/// وكل واحد بيتسمع بضغطة.
///
/// دي شاشة ولي الأمر: بيتأكد إن كل الأصوات اللي الطفل هيسمعها موجودة
/// ومسجّلة بصوت بشري، ويسمع أي مقطع قبل ما الطفل يوصله.
class AudioLibraryScreen extends ConsumerStatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  ConsumerState<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends ConsumerState<AudioLibraryScreen> {
  final TextEditingController _search = TextEditingController();

  /// مفتاح المجموعة المختارة، أو `null` يعني الكل.
  String? _groupKey;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<AudioGroup> all = audioGroups();
    final int totalClips =
        all.fold<int>(0, (int sum, AudioGroup group) => sum + group.clips.length);
    final List<AudioGroup> visible = _visibleGroups(all);

    // سطور القائمة: عنوان مجموعة، وبعده مقاطعه. القائمة بتتبني بالسطر عشان
    // الـ٣٣٨ مقطع ما يتبنوش كلهم مرة واحدة.
    final List<_ListRow> rows = <_ListRow>[
      for (final AudioGroup group in visible) ...<_ListRow>[
        _ListRow.header(group),
        for (final AudioClip clip in group.clips)
          _ListRow.clip(clip, group.color),
      ],
    ];

    final double horizontal = context.horizontalPadding;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: CustomScrollView(
              slivers: <Widget>[
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
                  sliver: SliverList.list(
                    children: <Widget>[
                      _header(context),
                      const SizedBox(height: 12),
                      _summary(totalClips, all.length),
                      const SizedBox(height: 12),
                      _searchBox(),
                      const SizedBox(height: 10),
                      _groupChips(all),
                    ],
                  ),
                ),
                if (visible.isEmpty)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 0),
                    sliver: SliverToBoxAdapter(
                      child: const BrutalCard(
                        color: AppColors.cream,
                        padding: EdgeInsets.all(14),
                        child: Text(
                          'مفيش صوت بالاسم ده — جرّب كلمة تانية.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: horizontal),
                    sliver: SliverList.builder(
                      itemCount: rows.length,
                      itemBuilder: (BuildContext context, int index) {
                        final _ListRow row = rows[index];
                        final AudioGroup? group = row.group;
                        if (group != null) {
                          return BrutalSectionTitle(
                            title: '${group.emoji} ${group.title}',
                            sub: '${group.clips.length} مقطع',
                          );
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ClipRow(clip: row.clip!, color: row.color),
                        );
                      },
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<AudioGroup> _visibleGroups(List<AudioGroup> all) {
    final String query = _query.trim();
    final List<AudioGroup> out = <AudioGroup>[];
    for (final AudioGroup group in all) {
      if (_groupKey != null && group.key != _groupKey) continue;
      final List<AudioClip> clips = query.isEmpty
          ? group.clips
          : group.clips
              .where((AudioClip clip) =>
                  clip.label.contains(query) ||
                  (clip.hint ?? '').contains(query) ||
                  clip.clip.contains(query))
              .toList();
      if (clips.isEmpty) continue;
      out.add(
        AudioGroup(
          key: group.key,
          title: group.title,
          emoji: group.emoji,
          color: group.color,
          clips: clips,
        ),
      );
    }
    return out;
  }

  Widget _header(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'مكتبة الصوت',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'كل الأصوات المسجّلة في التطبيق',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0x9914224A),
                ),
              ),
            ],
          ),
        ),
        BrutalBackButton(onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }

  Widget _summary(int totalClips, int groupCount) {
    return BrutalCard(
      color: AppColors.cream,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          const Icon(Icons.headphones_rounded, size: 26, color: AppColors.ink),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '$totalClips مقطع في $groupCount مجموعة',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'كلها مسجّلة بصوت بشري — مفيش نطق آلي خالص.',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0x9914224A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBox() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ink, width: 2.5),
        boxShadow: AppShadows.hardSm,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search_rounded, size: 18, color: Color(0x9914224A)),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
              decoration: const InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
                hintText: 'دوّر على صوت…',
                hintStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0x6614224A),
                ),
              ),
              onChanged: (String value) => setState(() => _query = value),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _search.clear();
                setState(() => _query = '');
              },
              child: const Icon(Icons.close_rounded, size: 16, color: Color(0x9914224A)),
            ),
        ],
      ),
    );
  }

  Widget _groupChips(List<AudioGroup> all) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: <Widget>[
        _chip(label: 'الكل', selected: _groupKey == null, onTap: () {
          setState(() => _groupKey = null);
        }),
        for (final AudioGroup group in all)
          _chip(
            label: group.title,
            selected: _groupKey == group.key,
            onTap: () {
              setState(() => _groupKey = group.key);
            },
          ),
      ],
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return BrutalButton(
      onPressed: onTap,
      color: selected ? AppColors.sun : AppColors.paper,
      radius: 999,
      shadows: AppShadows.hardSm,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

/// سطر في القائمة: عنوان مجموعة أو مقطع.
class _ListRow {
  _ListRow.header(this.group)
      : clip = null,
        color = 0;

  _ListRow.clip(this.clip, this.color) : group = null;

  final AudioGroup? group;
  final AudioClip? clip;
  final int color;
}

/// سطر مقطع واحد: اسمه + تلميح + زرار «اسمع».
class _ClipRow extends ConsumerWidget {
  const _ClipRow({required this.clip, required this.color});

  final AudioClip clip;
  final int color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrutalCard(
      color: AppColors.paper,
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shadows: AppShadows.hardSm,
      child: Row(
        children: <Widget>[
          Container(
            width: 8,
            height: 30,
            decoration: BoxDecoration(
              color: Color(color),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.ink, width: 1.5),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  clip.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                if (clip.hint != null)
                  Text(
                    clip.hint!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Color(0x9914224A),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SpeakerPill(clip: clip.clip, label: 'اسمع'),
        ],
      ),
    );
  }
}
