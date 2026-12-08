import 'dart:math';
import 'package:flutter/material.dart';
import 'data.dart';

const kBg = Color(0xFF0D0F12);
const kCard = Color(0xFF161A20);
const kBorder = Color(0xFF262C36);
const kGold = Color(0xFFF5B800);
const kGreen = Color(0xFF2ECC71);
const kCyan = Color(0xFF38BDF8);
const kOrange = Color(0xFFFB923C);
const kSilver = Color(0xFFC0C8D2);
const kMuted = Color(0xFF8B95A5);

Color groupColor(Group g) {
  switch (g) {
    case Group.story:
      return kOrange;
    case Group.director:
      return kCyan;
    case Group.online:
      return kGreen;
  }
}

IconData groupIcon(Group g) {
  switch (g) {
    case Group.story:
      return Icons.auto_stories_rounded;
    case Group.director:
      return Icons.movie_creation_rounded;
    case Group.online:
      return Icons.public_rounded;
  }
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: kBg,
      colorScheme: const ColorScheme.dark(
          primary: kGold, onPrimary: Colors.black, secondary: kGreen, surface: kCard),
      appBarTheme: const AppBarTheme(
          backgroundColor: kBg, surfaceTintColor: Colors.transparent, elevation: 0),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF11141A),
        surfaceTintColor: Colors.transparent,
        indicatorColor: kGold.withAlpha(40),
        labelTextStyle: WidgetStateProperty.all(
            const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ),
      dividerColor: kBorder,
    );

OutlineInputBorder _ob(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c));

InputDecoration inputDeco(String text, {IconData? icon, bool hint = false}) =>
    InputDecoration(
      labelText: hint ? null : text,
      hintText: hint ? text : null,
      prefixIcon: icon == null ? null : Icon(icon, size: 20, color: kMuted),
      filled: true,
      fillColor: kCard,
      isDense: true,
      border: _ob(kBorder),
      enabledBorder: _ob(kBorder),
      focusedBorder: _ob(kGold),
    );

class GCard extends StatelessWidget {
  final Widget child;
  final Color? accent;
  final EdgeInsetsGeometry padding;
  const GCard({super.key, required this.child, this.accent, this.padding = const EdgeInsets.all(18)});
  @override
  Widget build(BuildContext context) {
    final a = accent;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: a == null ? kBorder : a.withAlpha(80)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            a == null ? const Color(0xFF1B2028) : Color.alphaBlend(a.withAlpha(30), kCard),
            kCard,
          ],
        ),
      ),
      child: child,
    );
  }
}

class GBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const GBar({super.key, required this.value, required this.color, this.height = 12});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (_, v, __) => Container(
          height: height,
          decoration: BoxDecoration(
              color: const Color(0xFF0F1318),
              borderRadius: BorderRadius.circular(height),
              border: Border.all(color: kBorder)),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: v,
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(height),
                  boxShadow: [BoxShadow(color: color.withAlpha(90), blurRadius: 8)],
                ),
              ),
            ),
          ),
        ),
      );
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Pill(this.text, this.color, {super.key, this.icon});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withAlpha(35),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withAlpha(90)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (icon != null) ...[Icon(icon, size: 12, color: color), const SizedBox(width: 4)],
          Text(text, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(text.toUpperCase(),
            style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.6)),
      );
}

class StatBox extends StatelessWidget {
  final String label, value;
  final Color color;
  const StatBox(this.label, this.value, this.color, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 150,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: const Color(0xFF12161C),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: kBorder)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(color: color, fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
        ]),
      );
}

class RingPainter extends CustomPainter {
  final double v;
  final Color color;
  RingPainter(this.v, this.color);
  @override
  void paint(Canvas canvas, Size size) {
    const w = 16.0;
    final rect = const Offset(w / 2, w / 2) & Size(size.width - w, size.height - w);
    canvas.drawArc(rect, 0, 2 * pi, false,
        Paint()..style = PaintingStyle.stroke..strokeWidth = w..color = kBorder);
    if (v <= 0) return;
    canvas.drawArc(rect, -pi / 2, 2 * pi * v, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..color = color.withAlpha(70)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    canvas.drawArc(rect, -pi / 2, 2 * pi * v, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w
          ..strokeCap = StrokeCap.round
          ..color = color);
  }

  @override
  bool shouldRepaint(RingPainter o) => o.v != v || o.color != color;
}

class PlatinumRing extends StatelessWidget {
  final int done, total;
  final double size;
  const PlatinumRing(this.done, this.total, {super.key, this.size = 210});
  @override
  Widget build(BuildContext context) {
    final p = total == 0 ? 0.0 : done / total;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: p),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeOutCubic,
          builder: (_, v, __) =>
              CustomPaint(size: Size.square(size), painter: RingPainter(v, kGold)),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$done / $total',
              style: TextStyle(fontSize: size * 0.17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('${(p * 100).round()}% PLATINA',
              style: TextStyle(color: kGold, fontSize: size * 0.065, fontWeight: FontWeight.w700, letterSpacing: 1.4)),
        ]),
      ]),
    );
  }
}
