import 'package:material_ui/material_ui.dart';

import '../../domain/letter_images.dart';

/// صورة كلمة الحرف، أو الإيموجي لو مفيش صورة للكلمة دي.
///
/// الحرف نفسه مش بيتغير: ده بيتحط في خانة صورة الكلمة بس.
class LetterArt extends StatelessWidget {
  const LetterArt({
    super.key,
    required this.letterId,
    required this.emoji,
    required this.imageHeight,
    required this.emojiSize,
  });

  final int letterId;
  final String emoji;
  final double imageHeight;
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    final String? asset = letterImageFor(letterId);
    if (asset == null) {
      return Text(
        emoji,
        style: TextStyle(fontSize: emojiSize, height: 1),
      );
    }
    return Image.asset(
      asset,
      height: imageHeight,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}
