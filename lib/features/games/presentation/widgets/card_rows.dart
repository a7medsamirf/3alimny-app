import 'package:material_ui/material_ui.dart';

/// صفوف كروت بنفس المقاس، بحد أقصى للنسبة بين الطول والعرض.
///
/// الكروت بتاخد أكبر حجم ممكن في حدود النسبة، والمجموعة بتتوسّط رأسيًا،
/// والفراغ الزيادة بيروح في المسافات بين الصفوف — مش جوه الكارت.
class CardRows extends StatelessWidget {
  const CardRows({
    super.key,
    required this.rows,
    this.gap = 10,
    this.maxAspect = 1.3,
    this.maxRowGap = 48,
  });

  final List<List<Widget>> rows;
  final double gap;
  final double maxAspect;
  final double maxRowGap;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    int columns = 1;
    for (final List<Widget> row in rows) {
      if (row.length > columns) columns = row.length;
    }
    final int rowCount = rows.length;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double tileWidth = (c.maxWidth - gap * (columns - 1)) / columns;
        final double maxTileHeight = tileWidth * maxAspect;
        final double fitHeight =
            (c.maxHeight - gap * (rowCount - 1)) / rowCount;
        final double tileHeight = maxTileHeight < fitHeight
            ? maxTileHeight
            : fitHeight;
        final double spare = c.maxHeight - tileHeight * rowCount;
        final double rowGap = rowCount > 1
            ? (spare / (rowCount - 1)).clamp(gap, maxRowGap)
            : gap;
        final double blockHeight =
            tileHeight * rowCount + rowGap * (rowCount - 1);
        return Center(
          child: SizedBox(
            height: blockHeight < c.maxHeight ? blockHeight : c.maxHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                for (int r = 0; r < rowCount; r++) ...<Widget>[
                  if (r > 0) SizedBox(height: rowGap),
                  SizedBox(
                    height: tileHeight,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        for (
                          int col = 0;
                          col < rows[r].length;
                          col++
                        ) ...<Widget>[
                          if (col > 0) SizedBox(width: gap),
                          SizedBox(
                            width: tileWidth,
                            height: tileHeight,
                            child: rows[r][col],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
