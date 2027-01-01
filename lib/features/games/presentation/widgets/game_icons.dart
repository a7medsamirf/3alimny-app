/// أيقونات الألعاب: أيقونات فيكتور بدل الإيموجي.
///
/// الإيموجي مش مضمون: بيختلف شكله بين الأجهزة، وساعات بيطلع مربع فاضي لو
/// الجهاز مش لاقي خط الإيموجي. فكل لعبة ليها أيقونة من مكتبة Material
/// المرسومة، بنفس معنى الإيموجي اللي كان في علّمني.
library;

import 'package:material_ui/material_ui.dart';

/// أيقونة اللعبة من مفتاحها في الكتالوج.
IconData gameIcon(String key) {
  return switch (key) {
    // تفكير
    'memory' => Icons.style_rounded,
    'odd' => Icons.search_rounded,
    'patterns' => Icons.repeat_rounded,
    'missing' => Icons.help_outline_rounded,
    'sizecmp' => Icons.straighten_rounded,
    'shapes' => Icons.category_rounded,
    'trace' => Icons.gesture_rounded,
    'match' => Icons.extension_rounded,
    // حساب
    'seq' => Icons.format_list_numbered_rounded,
    'add' => Icons.add_circle_outline_rounded,
    'moreless' => Icons.balance_rounded,
    'tapcount' => Icons.touch_app_rounded,
    'countmatch' => Icons.calculate_rounded,
    'dots' => Icons.polyline_rounded,
    'numpad' => Icons.dialpad_rounded,
    'balloons' => Icons.celebration_rounded,
    'ntrace' => Icons.edit_rounded,
    // ألوان
    'findcolor' => Icons.palette_rounded,
    'colortrain' => Icons.train_rounded,
    'colorcards' => Icons.filter_none_rounded,
    'color' => Icons.format_color_fill_rounded,
    // بازل وموسيقى
    'puzzle' => Icons.extension_rounded,
    'music' => Icons.piano_rounded,
    // مراجعة
    'first' => Icons.image_rounded,
    'find' => Icons.travel_explore_rounded,
    'order' => Icons.sort_rounded,
    'word' => Icons.text_fields_rounded,
    'spell' => Icons.spellcheck_rounded,
    'wordpic' => Icons.image_search_rounded,
    'listen' => Icons.hearing_rounded,
    'position' => Icons.place_rounded,
    'wildfarm' => Icons.public_rounded,
    'babymatch' => Icons.pets_rounded,
    'animalsound' => Icons.volume_up_rounded,
    'quiz' => Icons.emoji_events_rounded,
    'firstsound' => Icons.record_voice_over_rounded,
    'soundhunt' => Icons.graphic_eq_rounded,
    _ => Icons.sports_esports_rounded,
  };
}
