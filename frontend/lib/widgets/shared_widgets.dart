import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

// ── Gradient App Bar ───────────────────────────────────────
class GradientHeader extends StatelessWidget {
  final Widget child;
  final double height;
  final LinearGradient gradient;
  final double bottomRadius;

  const GradientHeader({
    super.key,
    required this.child,
    this.height = 180,
    this.gradient = AppColors.orangeGradient,
    this.bottomRadius = 32,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(bottomRadius),
          bottomRight: Radius.circular(bottomRadius),
        ),
      ),
      child: child,
    );
  }
}

// ── Pawcare Card ───────────────────────────────────────────
class PawCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double radius;
  final Color color;

  const PawCard({
    super.key,
    required this.child,
    this.padding,
    this.radius = 20,
    this.color = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: AppColors.orange.withOpacity(0.10),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

// ── Section Header ─────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title,
          style: GoogleFonts.nunito(
            fontSize: 15, fontWeight: FontWeight.w800,
            color: AppColors.textDark)),
        if (actionText != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionText!,
              style: GoogleFonts.nunito(
                fontSize: 12, fontWeight: FontWeight.w700,
                color: AppColors.orange)),
          ),
      ],
    );
  }
}

// ── Filter Chip Row ────────────────────────────────────────
class FilterChipRow extends StatefulWidget {
  final List<String> chips;
  const FilterChipRow({super.key, required this.chips});

  @override
  State<FilterChipRow> createState() => _FilterChipRowState();
}

class _FilterChipRowState extends State<FilterChipRow> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(widget.chips.length, (i) {
          final active = i == _selected;
          return GestureDetector(
            onTap: () => setState(() => _selected = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(left: i == 0 ? 0 : 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: active ? AppColors.orange : AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: active ? AppColors.orange : AppColors.navBorder,
                  width: 1.5,
                ),
              ),
              child: Text(
                widget.chips[i],
                style: GoogleFonts.nunito(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: active ? AppColors.white : AppColors.textMid),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// ── Orange Button ──────────────────────────────────────────
class OrangeButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double? width;
  final double height;

  const OrangeButton({
    super.key,
    required this.label,
    required this.onTap,
    this.width,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width ?? double.infinity,
        height: height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.orange, Color(0xFFFFAC6A)],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.orange.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.nunito(
            fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.white),
        ),
      ),
    );
  }
}

// ── Back button ────────────────────────────────────────────
class PawBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  final Color bgColor;
  final Color iconColor;

  const PawBackButton({
    super.key,
    this.onTap,
    this.bgColor = const Color(0x40FFFFFF),
    this.iconColor = AppColors.white,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => Navigator.pop(context),
      child: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.arrow_back_ios_new_rounded, color: iconColor, size: 16),
      ),
    );
  }
}
