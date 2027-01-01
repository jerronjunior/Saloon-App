import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../animations/luxury_animations.dart';
import '../theme/app_colors.dart';

/// Full-screen Dark Luxury Gradient + Radial Purple/Blue Ambient Glow canvas.
class DarkLuxuryCanvas extends StatelessWidget {
  final Widget child;
  const DarkLuxuryCanvas({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(painter: AmbientDepthPainter(isDark: isDark)),
        child,
      ],
    );
  }
}

/// 3D-inspired interactive dark-gradient card with Matrix4 perspective tilt,
/// subtle glass border reflection, and purple-tinted depth shadow.
class Perspective3DCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? color;
  final Gradient? gradient;
  final bool enableTilt;
  final Border? border;
  final bool elevatedGlow;

  const Perspective3DCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.color,
    this.gradient,
    this.enableTilt = true,
    this.border,
    this.elevatedGlow = false,
  });

  @override
  State<Perspective3DCard> createState() => _Perspective3DCardState();
}

class _Perspective3DCardState extends State<Perspective3DCard> {
  double _rotX = 0;
  double _rotY = 0;
  bool _pressed = false;

  void _updateTilt(Offset localPos, Size size) {
    if (!widget.enableTilt || size.width == 0 || size.height == 0) return;
    final dx = ((localPos.dx / size.width) - 0.5) * 2;
    final dy = ((localPos.dy / size.height) - 0.5) * 2;
    setState(() {
      _rotY = dx * 0.07;
      _rotX = -dy * 0.07;
    });
  }

  void _resetTilt() {
    setState(() {
      _rotX = 0;
      _rotY = 0;
      _pressed = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0014)
      ..rotateX(_rotX)
      ..rotateY(_rotY)
      ..scale(_pressed ? 0.978 : 1.0);

    final effectiveGradient =
        widget.gradient ?? (widget.color == null && isDark ? AppColors.cardGradient : null);

    return GestureDetector(
      onTapDown: (d) {
        if (widget.onTap != null) HapticFeedback.selectionClick();
        setState(() => _pressed = true);
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) _updateTilt(d.localPosition, box.size);
      },
      onPanUpdate: (d) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null) _updateTilt(d.localPosition, box.size);
      },
      onTapUp: (_) {
        _resetTilt();
        widget.onTap?.call();
      },
      onTapCancel: _resetTilt,
      onPanEnd: (_) => _resetTilt(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        transform: transform,
        transformAlignment: Alignment.center,
        padding: widget.padding,
        decoration: BoxDecoration(
          color: effectiveGradient == null
              ? (widget.color ?? (isDark ? AppColors.cardBackground : AppColors.lightSurface))
              : null,
          gradient: effectiveGradient,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: widget.border ??
              Border.all(
                color: isDark ? AppColors.glassBorder : AppColors.lightBorder,
                width: 1,
              ),
          boxShadow: widget.elevatedGlow
              ? AppColors.primaryGlowShadow
              : AppColors.glassCardShadow(isDark),
        ),
        child: widget.child,
      ),
    );
  }
}

/// Exact Frosted Glassmorphism Panel matching:
/// background: rgba(25, 32, 65, 0.72), blur(20px), border: 1px solid rgba(255,255,255,0.09)
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final Color? tint;
  final Color? borderColor;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.borderRadius = 20,
    this.blur = 10,
    this.tint,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: tint ??
                (isDark
                    ? AppColors.glassFill
                    : AppColors.lightSurface.withValues(alpha: 0.82)),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: borderColor ??
                  (isDark ? AppColors.glassBorder : AppColors.lightBorder),
              width: 1,
            ),
            boxShadow: AppColors.glassCardShadow(isDark),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Cached network image with dark navy shimmer loading placeholder & clean fallback.
class SalonNetworkImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const SalonNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final img = CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      memCacheWidth: 640,
      maxWidthDiskCache: 800,
      fadeInDuration: const Duration(milliseconds: 180),
      placeholder: (_, __) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.cardGradient : null,
          color: isDark ? null : AppColors.lightBorder,
        ),
      ),
      errorWidget: (_, __, ___) => Container(
        width: width,
        height: height,
        color: isDark ? AppColors.elevatedSurface : AppColors.lightBorder,
        alignment: Alignment.center,
        child: const Icon(Icons.auto_awesome_rounded, color: AppColors.primaryPurple, size: 28),
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}

class SectionHeading extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionLabel!,
              style: const TextStyle(
                color: AppColors.cyanAccent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({super.key, required this.label, required this.color});

  factory StatusBadge.forStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
      case 'approved':
      case 'available':
      case 'paid':
        return StatusBadge(label: status, color: AppColors.success);
      case 'review required':
      case 'pending':
      case 'upcoming':
      case 'busy':
        return StatusBadge(label: status, color: AppColors.warning);
      case 'cancelled':
      case 'rejected':
        return StatusBadge(label: status, color: AppColors.error);
      case 'featured':
        return StatusBadge(label: status, color: AppColors.cyanAccent);
      default:
        return StatusBadge(label: status, color: AppColors.electricViolet);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
        ),
      ),
    );
  }
}

/// Primary Gradient Button (`#7657FF` -> `#4169FF`) with soft glow & tactile press.
class LuxuryGoldButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool loading;
  final Gradient? gradient;

  const LuxuryGoldButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.loading = false,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: disabled ? null : (gradient ?? AppColors.primaryGradient),
        color: disabled ? AppColors.elevatedSurface : null,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: disabled
              ? AppColors.border
              : Colors.white.withValues(alpha: 0.16),
        ),
        boxShadow: disabled ? null : AppColors.primaryGlowShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: loading || disabled
              ? null
              : () {
                  HapticFeedback.lightImpact();
                  onPressed?.call();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                else ...[
                  if (icon != null) ...[
                    Icon(
                      icon,
                      size: 18,
                      color: disabled ? AppColors.textMuted : Colors.white,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      color: disabled ? AppColors.textMuted : Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class EmptyStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryPurple.withValues(alpha: 0.24),
                    AppColors.royalBlue.withValues(alpha: 0.16),
                  ],
                ),
                border: Border.all(color: AppColors.primaryPurple.withValues(alpha: 0.35)),
              ),
              child: Icon(icon, size: 32, color: AppColors.cyanAccent),
            ),
            const SizedBox(height: 16),
            Text(title,
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(subtitle,
                textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              LuxuryGoldButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}

/// Interactive Before-and-After comparison slider with purple-cyan glowing divider.
class BeforeAfterComparisonSlider extends StatefulWidget {
  final Widget before;
  final Widget after;
  final double height;
  final String beforeLabel;
  final String afterLabel;

  const BeforeAfterComparisonSlider({
    super.key,
    required this.before,
    required this.after,
    this.height = 310,
    this.beforeLabel = 'BEFORE',
    this.afterLabel = 'AI PREVIEW',
  });

  @override
  State<BeforeAfterComparisonSlider> createState() => _BeforeAfterComparisonSliderState();
}

class _BeforeAfterComparisonSliderState extends State<BeforeAfterComparisonSlider> {
  double _fraction = 0.5;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return GestureDetector(
            onHorizontalDragUpdate: (d) {
              setState(() => _fraction = (_fraction + d.delta.dx / w).clamp(0.06, 0.94));
            },
            child: SizedBox(
              height: widget.height,
              width: w,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  widget.after,
                  ClipRect(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: _fraction,
                      child: SizedBox(width: w, height: widget.height, child: widget.before),
                    ),
                  ),
                  Positioned(
                    left: w * _fraction - 1.5,
                    top: 0,
                    bottom: 0,
                    child: Container(
                      width: 3,
                      decoration: const BoxDecoration(gradient: AppColors.accentGradient),
                    ),
                  ),
                  Positioned(
                    left: w * _fraction - 20,
                    top: widget.height / 2 - 20,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: AppColors.primaryGlowShadow,
                      ),
                      child: const Icon(Icons.compare_arrows_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                  Positioned(left: 12, top: 12, child: _pill(widget.beforeLabel)),
                  Positioned(right: 12, top: 12, child: _pill(widget.afterLabel)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _pill(String text) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      borderRadius: 999,
      tint: AppColors.deepBackground.withValues(alpha: 0.72),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
        ),
      ),
    );
  }
}

/// Animated 3D Electric Violet -> Royal Blue -> Cyan floating AI Assistant Orb.
class FloatingAiAssistantButton extends StatefulWidget {
  final VoidCallback onTap;
  const FloatingAiAssistantButton({super.key, required this.onTap});

  @override
  State<FloatingAiAssistantButton> createState() => _FloatingAiAssistantButtonState();
}

class _FloatingAiAssistantButtonState extends State<FloatingAiAssistantButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        final dy = -3.0 * (0.5 - (_ctrl.value - 0.5).abs()) * 2;
        return Transform.translate(
          offset: Offset(0, dy),
          child: GestureDetector(
            onTap: () {
              HapticFeedback.mediumImpact();
              widget.onTap();
            },
            child: Semantics(
              label: 'Open Beauty Assistant AI Chat',
              button: true,
              child: SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(64, 64),
                      painter: LuxuryOrbitalRingPainter(
                        angle: _ctrl.value * 6.28318,
                        color: AppColors.cyanAccent,
                      ),
                    ),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          center: Alignment(-0.35, -0.35),
                          radius: 0.95,
                          colors: [
                            AppColors.cyanAccent,
                            AppColors.primaryPurple,
                            AppColors.royalBlue,
                          ],
                        ),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1.2),
                        boxShadow: AppColors.primaryGlowShadow,
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 23),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
