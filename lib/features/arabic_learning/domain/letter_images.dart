/// صور كلمات الحروف — الرسمات المرسومة اللي جوه `assets/images/letters/opt/`.
///
/// الملفات أصلها PNG بحجم ١٠٢٤ وخلفية شفافة، واتقص هامشها واتصغّرت لـ٥١٢
/// واتحوّلت WebP. الاسم بيقول الحرف والكلمة: `01_alef_lion` يعني حرف أَلِف
/// وكلمته أَسَد.
///
/// الصور بتتعرض في كارت تفاصيل الحرف مكان الإيموجي. الحرف نفسه وشكله
/// الستيكر مش بيتغيروا في أي شاشة.
library;

// TODO(ahmed): ست صور كلمتها مختلفة عن كلمة التطبيق والصوت المسجّل.
// دلوقتي الصورة بتتعرض زي ما هي (قرار أحمد ١/١: يمشي عادي والكلمات هو
// هيعدّلها بنفسه بعدين). لما الكلمة تتغير، لازم تتسجل من جديد كمان لأن
// صوت الكلمة مسجّل (word-*.mp3).
//
//   ر  التطبيق: رِيشَة   ·  الصورة: رُمّان    (10_raa_pomegranate)
//   د  التطبيق: دَجَاجَة ·  الصورة: دِيك       (08_daal_rooster)
//   ص  التطبيق: صَقْر    ·  الصورة: صَارُوخ   (14_saad_rocket)
//   ع  التطبيق: عِنَب     ·  الصورة: عَيْن      (18_ayn_eye)
//   ق  التطبيق: قَمَر     ·  الصورة: قِطَّة      (21_qaaf_cat)
//   ك  التطبيق: كِتَاب    ·  الصورة: جِرْو      (22_kaaf_puppy)

/// رقم الحرف في الترتيب الأبجدي ← مسار الصورة.
const Map<int, String> letterImageAssets = <int, String>{
  1: 'assets/images/letters/opt/01_alef_lion.webp',
  2: 'assets/images/letters/opt/02_baa_duck.webp',
  3: 'assets/images/letters/opt/03_taa_apple.webp',
  4: 'assets/images/letters/opt/04_thaa_fox.webp',
  5: 'assets/images/letters/opt/05_jeem_camel.webp',
  6: 'assets/images/letters/opt/06_haa_horse.webp',
  7: 'assets/images/letters/opt/07_khaa_sheep.webp',
  8: 'assets/images/letters/opt/08_daal_rooster.webp',
  9: 'assets/images/letters/opt/09_dhaal_corn.webp',
  10: 'assets/images/letters/opt/10_raa_pomegranate.webp',
  11: 'assets/images/letters/opt/11_zaa_giraffe.webp',
  12: 'assets/images/letters/opt/12_seen_fish.webp',
  13: 'assets/images/letters/opt/13_sheen_sun.webp',
  14: 'assets/images/letters/opt/14_saad_rocket.webp',
  15: 'assets/images/letters/opt/15_daad_frog.webp',
  16: 'assets/images/letters/opt/16_taa_airplane.webp',
  17: 'assets/images/letters/opt/17_zhaa_envelope.webp',
  18: 'assets/images/letters/opt/18_ayn_eye.webp',
  19: 'assets/images/letters/opt/19_ghayn_deer.webp',
  20: 'assets/images/letters/opt/20_faa_elephant.webp',
  21: 'assets/images/letters/opt/21_qaaf_cat.webp',
  22: 'assets/images/letters/opt/22_kaaf_puppy.webp',
  23: 'assets/images/letters/opt/23_laam_lemon.webp',
  24: 'assets/images/letters/opt/24_meem_banana.webp',
  25: 'assets/images/letters/opt/25_noon_bee.webp',
  26: 'assets/images/letters/opt/26_haa_hoopoe.webp',
  27: 'assets/images/letters/opt/27_waaw_flower.webp',
  28: 'assets/images/letters/opt/28_yaa_hand.webp',
};

/// صورة كلمة الحرف لو موجودة، وإلا null (فيتعرض الإيموجي).
String? letterImageFor(int id) => letterImageAssets[id];
