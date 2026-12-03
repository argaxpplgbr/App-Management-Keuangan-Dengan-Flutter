import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet: pink permen, lilac, ungu anggur. Hijau hanya untuk uang masuk.
class C {
  static const bg = Color(0xFFFDEEF8);
  static const cream = Color(0xFFFFF6FC);
  static const pink = Color(0xFFFF8FC8);
  static const lilac = Color(0xFFC4AEFF);
  static const grape = Color(0xFF7B5CE6);
  static const ink = Color(0xFF3B2A6B);
  static const inkSoft = Color(0xFF6F5E9C);
  static const income = Color(0xFF14876B);
  static const expense = Color(0xFFD6317F);
  static const peach = Color(0xFFFFC9AA);
  static const mint = Color(0xFFA9E8D4);
}

Color a(Color c, double o) => c.withAlpha((o * 255).round());
Color shade(Color c, double d) {
  final h = HSLColor.fromColor(c);
  return h.withLightness((h.lightness + d).clamp(0.0, 1.0)).toColor();
}

ThemeData clayTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: C.grape, surface: C.bg),
  );
  return base.copyWith(
    scaffoldBackgroundColor: C.bg,
    textTheme: GoogleFonts.fredokaTextTheme(base.textTheme)
        .apply(bodyColor: C.ink, displayColor: C.ink),
  );
}

/// Permukaan tanah liat: gradasi lembut, bayangan gelap di kanan-bawah,
/// sorot putih di kiri-atas, dan penyok sedikit saat ditekan.
class Clay extends StatefulWidget {
  const Clay({
    super.key,
    required this.child,
    this.color = C.cream,
    this.radius = 28,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.label,
  });
  final Widget child;
  final Color color;
  final double radius;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final String? label;

  @override
  State<Clay> createState() => _ClayState();
}

class _ClayState extends State<Clay> {
  bool down = false;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(widget.radius);
    final c = widget.color;
    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [shade(c, .05), c, shade(c, -.06)],
        ),
        boxShadow: down
            ? [BoxShadow(color: a(shade(c, -.28), .35), offset: const Offset(3, 4), blurRadius: 8)]
            : [
                BoxShadow(color: a(shade(c, -.28), .38), offset: const Offset(10, 12), blurRadius: 24),
                BoxShadow(color: a(Colors.white, .95), offset: const Offset(-8, -8), blurRadius: 16),
              ],
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [a(Colors.white, .4), a(Colors.white, 0), a(Colors.white, 0), a(shade(c, -.3), .14)],
          stops: const [0, .3, .75, 1],
        ),
      ),
      child: widget.child,
    );
    if (widget.onTap == null) return body;
    return Semantics(
      button: true,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => down = true),
        onTapUp: (_) => setState(() => down = false),
        onTapCancel: () => setState(() => down = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: down ? .96 : 1,
          duration: const Duration(milliseconds: 120),
          child: body,
        ),
      ),
    );
  }
}

class ClayButton extends StatelessWidget {
  const ClayButton(this.label, {super.key, required this.onTap, this.color = C.grape, this.icon, this.small = false});
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final fg = color == C.grape ? Colors.white : C.ink;
    return Clay(
      color: color,
      radius: 22,
      padding: EdgeInsets.symmetric(horizontal: small ? 16 : 22, vertical: small ? 10 : 15),
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, color: fg, size: 20), const SizedBox(width: 8)],
          Text(label, style: TextStyle(color: fg, fontSize: small ? 14 : 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Kolom isian "tertekan ke dalam" (kebalikan Clay).
class ClayField extends StatelessWidget {
  const ClayField({super.key, required this.controller, required this.hint, this.number = false, this.prefix, this.onChanged});
  final TextEditingController controller;
  final String hint;
  final bool number;
  final String? prefix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: a(Colors.white, .9), width: 2),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF2D2E9), Color(0xFFFFF1FA)],
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: C.ink),
        cursorColor: C.grape,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: hint,
          hintStyle: const TextStyle(color: C.inkSoft),
          prefixText: prefix,
          prefixStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: C.ink),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

/// Pilihan tunggal berupa deretan kapsul clay.
class Pick<T> extends StatelessWidget {
  const Pick({super.key, required this.items, required this.value, required this.onChanged});
  final List<(T, String)> items;
  final T? value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 14,
      children: [
        for (final (v, label) in items)
          Clay(
            color: v == value ? C.pink : C.cream,
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            onTap: () => onChanged(v),
            label: label,
            child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
          ),
      ],
    );
  }
}

/// Tabung isi: dipakai untuk pengeluaran vs pemasukan dan progres target.
class Tube extends StatelessWidget {
  const Tube({super.key, required this.value, this.color = C.pink});
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 22,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: a(Colors.white, .8), width: 1.5),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFEBC9E1), Color(0xFFFFEFF9)],
        ),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (_, x, __) => FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: x,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [shade(color, .1), color],
              ),
              boxShadow: [BoxShadow(color: a(shade(color, -.3), .4), offset: const Offset(1, 2), blurRadius: 4)],
            ),
          ),
        ),
      ),
    );
  }
}
