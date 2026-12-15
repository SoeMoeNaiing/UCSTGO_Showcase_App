import 'package:flutter/material.dart';

/// Shared gradient for all primary action buttons.
/// Dark teal → cyan → navy (matches the MARK PROJECT CTA).
const LinearGradient kButtonGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
    Color(0xFF042F2E),
    Color(0xFF0891B2),
    Color(0xFF0F172A),
  ],
  stops: [0.0, 0.5, 1.0],
);

/// Primary action button with the shared gradient background.
/// Use for main CTAs — MARK, UPDATE, SAVE, SIGN IN, CONFIRM.
/// Secondary actions (CANCEL, LOG OUT) keep their neutral/semantic color.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    this.borderRadius = 12,
    this.minHeight,
    this.fullWidth = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsets padding;
  final double borderRadius;
  final double? minHeight;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          width: fullWidth ? double.infinity : null,
          constraints: minHeight != null
              ? BoxConstraints(minHeight: minHeight!)
              : null,
          padding: padding,
          decoration: BoxDecoration(
            gradient: disabled ? null : kButtonGradient,
            color: disabled ? const Color(0xFF334155) : null,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: disabled
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF0891B2).withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Convenience wrapper with icon + label — mimics FilledButton.icon's API.
class GradientButtonIcon extends StatelessWidget {
  const GradientButtonIcon({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.label,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
    this.borderRadius = 10,
    this.minHeight = 36,
  });

  final VoidCallback? onPressed;
  final Widget icon;
  final Widget label;
  final EdgeInsets padding;
  final double borderRadius;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      onPressed: onPressed,
      padding: padding,
      borderRadius: borderRadius,
      minHeight: minHeight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconTheme.merge(
            data: const IconThemeData(color: Colors.white, size: 14),
            child: icon,
          ),
          const SizedBox(width: 6),
          DefaultTextStyle(
            style: const TextStyle(color: Colors.white),
            child: label,
          ),
        ],
      ),
    );
  }
}
