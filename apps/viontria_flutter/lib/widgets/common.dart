import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../domain/demo_store.dart';

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.padding});
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding ?? const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: VColors.stroke),
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Color(0x10254B48), blurRadius: 20, offset: Offset(0, 5)),
          ],
        ),
        child: child,
      );
}

class PageHeading extends StatelessWidget {
  const PageHeading({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.trailing,
  });
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 25),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Kicker(eyebrow),
                  const SizedBox(height: 8),
                  Text(title, style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 7),
                  Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
            if (trailing != null && MediaQuery.sizeOf(context).width >= 560) ...[
              const SizedBox(width: 10),
              trailing!,
            ],
          ],
        ),
      );
}

class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 10,
          color: VColors.brand,
          letterSpacing: 1.8,
          fontWeight: FontWeight.w800,
        ),
      );
}

enum VBadgeShade { mint, peach, gray }

class VBadge extends StatelessWidget {
  const VBadge(this.label, {super.key, this.icon, this.shade = VBadgeShade.mint});
  final String label;
  final IconData? icon;
  final VBadgeShade shade;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (shade) {
      VBadgeShade.mint => (const Color(0xFFE2F6EF), const Color(0xFF1A927B)),
      VBadgeShade.peach => (const Color(0xFFFFF1DF), const Color(0xFFBF8A3C)),
      VBadgeShade.gray => (const Color(0xFFEEF2F2), const Color(0xFF73898A)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(label,
                style: TextStyle(
                  color: foreground,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                )),
          ),
        ],
      ),
    );
  }
}

enum VButtonKind { primary, soft, white, outline, subtle }

class VButton extends StatelessWidget {
  const VButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = VButtonKind.primary,
    this.full = false,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final VButtonKind kind;
  final bool full;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (kind) {
      VButtonKind.primary => (VColors.brand, Colors.white),
      VButtonKind.soft => (const Color(0xFFE8F8F3), VColors.brandDark),
      VButtonKind.white => (Colors.white, const Color(0xFF176E66)),
      VButtonKind.outline => (Colors.white, VColors.brandDark),
      VButtonKind.subtle => (const Color(0xFFF3F7F6), const Color(0xFF5D8584)),
    };
    final style = FilledButton.styleFrom(
      backgroundColor: background,
      foregroundColor: foreground,
      minimumSize: Size(0, compact ? 37 : 43),
      padding: EdgeInsets.symmetric(horizontal: compact ? 13 : 19, vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(compact ? 9 : 12),
        side: kind == VButtonKind.outline
            ? const BorderSide(color: Color(0xFFBDDFD5))
            : BorderSide.none,
      ),
      textStyle: TextStyle(fontSize: compact ? 11 : 12, fontWeight: FontWeight.w800),
    );
    return SizedBox(
      width: full ? double.infinity : null,
      child: FilledButton(
        style: style,
        onPressed: onPressed,
        child: Row(
          mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: compact ? 16 : 18),
              const SizedBox(width: 7),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              height: 49,
              width: 49,
              decoration: BoxDecoration(
                  color: tint, borderRadius: BorderRadius.circular(15)),
              child: Icon(icon,
                  color: tint == VColors.peach
                      ? const Color(0xFFDFA154)
                      : tint == VColors.lavender
                          ? const Color(0xFF8D80C7)
                          : VColors.brand,
                  size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(color: VColors.muted, fontSize: 11)),
                  const SizedBox(height: 6),
                  Text(value,
                      style: const TextStyle(
                        color: VColors.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      )),
                ],
              ),
            ),
          ],
        ),
      );
}

class SafetyNote extends StatelessWidget {
  const SafetyNote({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F7F3),
          border: Border.all(color: const Color(0xFFE0EAE4)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.verified_user_outlined,
                color: VColors.brand, size: 23),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text,
                  style: const TextStyle(
                    color: Color(0xFF67847A),
                    height: 1.6,
                    fontSize: 12,
                  )),
            ),
          ],
        ),
      );
}

class PillIllustration extends StatelessWidget {
  const PillIllustration({super.key, required this.color, this.large = false});
  final PillColor color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final (background, accent) = switch (color) {
      PillColor.mint => (const Color(0xFFE5F7F1), const Color(0xFF68CBB5)),
      PillColor.peach => (const Color(0xFFFFF1E4), const Color(0xFFF3B67C)),
      PillColor.violet => (const Color(0xFFF0EDFF), const Color(0xFFA799EE)),
    };
    final outer = large ? 75.0 : 42.0;
    return Container(
      width: outer,
      height: outer,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(large ? 20 : 12),
      ),
      child: Transform.rotate(
        angle: -math.pi / 5.1,
        child: Container(
          width: large ? 48 : 27,
          height: large ? 21 : 13,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(40),
            gradient: LinearGradient(
              colors: [Colors.white, Colors.white, accent, accent],
              stops: const [0, .49, .5, 1],
            ),
            boxShadow: const [BoxShadow(color: Color(0x16000000), blurRadius: 5)],
          ),
        ),
      ),
    );
  }
}

class RingProgress extends StatelessWidget {
  const RingProgress({super.key, required this.value, this.size = 166});
  final double value;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: size,
        width: size,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value.clamp(0.0, 1.0).toDouble()),
          duration: const Duration(milliseconds: 550),
          builder: (context, current, _) => Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: current,
                  strokeWidth: 15,
                  backgroundColor: const Color(0xFFE8F3EF),
                  color: VColors.brand,
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${(current * 100).round()}%',
                      style: const TextStyle(
                        fontSize: 35,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A504B),
                      )),
                  const Text('confirmado',
                      style: TextStyle(color: VColors.muted, fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      );
}
