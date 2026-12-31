import 'package:material_ui/material_ui.dart';

/// عمود واحد في المعداد: خرزة علوية بقيمة 5، وأربع خرزات سفلية بقيمة 1.
class _Rod {
  bool upper = false;
  int lower = 0;

  int get value => (upper ? 5 : 0) + lower;

  void reset() {
    upper = false;
    lower = 0;
  }
}

/// معداد السوروبان التفاعلي.
///
/// يعمل باللمس على الهاتف والتابلت وبالماوس على ويندوز (كلاهما يمر عبر
/// [GestureDetector] نفسه). عدد الأعمدة يأتي من مستوى الصعوبة: عمود واحد
/// للمستوى السهل، وعمودان للمتوسط، وثلاثة للصعب — وتتغير القيمة المعروضة
/// تلقائيًا عند تغيير عدد الأعمدة.
class SorobanAbacus extends StatefulWidget {
  const SorobanAbacus({
    super.key,
    required this.columns,
    this.onChanged,
  });

  /// عدد الأعمدة (خانات العدد).
  final int columns;

  /// يُنادى عند كل تغيير بالقيمة الحالية.
  final ValueChanged<int>? onChanged;

  @override
  State<SorobanAbacus> createState() => _SorobanAbacusState();
}

class _SorobanAbacusState extends State<SorobanAbacus> {
  static const Color _wood = Color(0xFFB07A45);
  static const Color _woodDark = Color(0xFF7A4E24);
  static const Color _beadActive = Color(0xFFFFB020);
  static const Color _beadIdle = Color(0xFFE7E1D6);

  late List<_Rod> _rods;

  @override
  void initState() {
    super.initState();
    _rods = _buildRods(widget.columns);
  }

  @override
  void didUpdateWidget(covariant SorobanAbacus oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.columns != widget.columns) {
      _rods = _buildRods(widget.columns);
      WidgetsBinding.instance.addPostFrameCallback((_) => _notify());
    }
  }

  List<_Rod> _buildRods(int count) =>
      List<_Rod>.generate(count, (_) => _Rod());

  int get value {
    int total = 0;
    for (int i = 0; i < _rods.length; i++) {
      total += _rods[i].value * _pow10(_rods.length - 1 - i);
    }
    return total;
  }

  int _pow10(int exponent) {
    int result = 1;
    for (int i = 0; i < exponent; i++) {
      result *= 10;
    }
    return result;
  }

  void _notify() {
    widget.onChanged?.call(value);
  }

  void _toggleUpper(int rodIndex) {
    setState(() => _rods[rodIndex].upper = !_rods[rodIndex].upper);
    _notify();
  }

  /// لمس خرزة سفلية: تُرفع هي وكل ما فوقها، أو تُنزل كلها.
  void _tapLower(int rodIndex, int beadIndex) {
    final _Rod rod = _rods[rodIndex];
    setState(() {
      rod.lower = beadIndex < rod.lower ? beadIndex : beadIndex + 1;
    });
    _notify();
  }

  String _placeName(int index) {
    // من اليمين (الآحاد) إلى اليسار.
    const List<String> names = <String>['آحاد', 'عشرات', 'مئات', 'آلاف'];
    final int fromRight = _rods.length - 1 - index;
    if (fromRight < names.length) return names[fromRight];
    return '١٠^$fromRight';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: _wood,
        borderRadius: BorderRadius.circular(22),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _woodDark.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int rodIndex = 0; rodIndex < _rods.length; rodIndex++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: _RodView(
                  rod: _rods[rodIndex],
                  placeName: _placeName(rodIndex),
                  onUpperTap: () => _toggleUpper(rodIndex),
                  onLowerTap: (int beadIndex) => _tapLower(rodIndex, beadIndex),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// رسم عمود واحد: الخرزة العلوية، العارضة، ثم أربع خرزات سفلية.
class _RodView extends StatelessWidget {
  const _RodView({
    required this.rod,
    required this.placeName,
    required this.onUpperTap,
    required this.onLowerTap,
  });

  final _Rod rod;
  final String placeName;
  final VoidCallback onUpperTap;
  final ValueChanged<int> onLowerTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Bead(active: rod.upper, onTap: onUpperTap, label: '٥'),
        Container(
          height: 5,
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: _SorobanAbacusState._woodDark,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        for (int beadIndex = 0; beadIndex < 4; beadIndex++)
          _Bead(
            active: beadIndex < rod.lower,
            onTap: () => onLowerTap(beadIndex),
            label: '١',
          ),
        const SizedBox(height: 8),
        Text(
          placeName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// خرزة واحدة.
class _Bead extends StatelessWidget {
  const _Bead({
    required this.active,
    required this.onTap,
    required this.label,
  });

  final bool active;
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: 'خرزة $label ${active ? "مفعّلة" : "غير مفعّلة"}',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 26,
            decoration: BoxDecoration(
              color: active
                  ? _SorobanAbacusState._beadActive
                  : _SorobanAbacusState._beadIdle,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: active
                    ? const Color(0xFFE09A12)
                    : const Color(0xFFCFC7B8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
