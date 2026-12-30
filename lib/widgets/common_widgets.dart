import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../services/game_controller.dart';
import '../services/sound_service.dart';
import '../theme/nomzo_theme.dart';

class NomzoBackdrop extends StatefulWidget {
  final Widget child;
  final bool animate;
  const NomzoBackdrop({
    super.key,
    required this.child,
    this.animate = true,
  });

  @override
  State<NomzoBackdrop> createState() => _NomzoBackdropState();
}

class _NomzoBackdropState extends State<NomzoBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    final rng = Random(42);
    _stars = List.generate(
      26,
      (i) => _Star(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        r: 1.2 + rng.nextDouble() * 2.2,
        phase: rng.nextDouble() * pi * 2,
        color: i % 3 == 0
            ? NomzoColors.yellow
            : (i % 5 == 0 ? NomzoColors.orangeLight : Colors.white),
      ),
    );
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    if (widget.animate) _ctrl.repeat();
  }

  @override
  void didUpdateWidget(covariant NomzoBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.animate && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF2B1255),
            Color(0xFF1E0E38),
            Color(0xFF140829),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ctrl,
                builder: (_, _) => CustomPaint(
                  painter: _StarsPainter(_stars, _ctrl.value * pi * 2),
                ),
              ),
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}

class _Star {
  final double x, y, r, phase;
  final Color color;
  _Star({
    required this.x,
    required this.y,
    required this.r,
    required this.phase,
    required this.color,
  });
}

class _StarsPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;
  _StarsPainter(this.stars, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    for (final s in stars) {
      final twinkle = 0.25 + 0.55 * (0.5 + 0.5 * sin(t + s.phase));
      p.color = s.color.withValues(alpha: twinkle);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.r,
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter oldDelegate) =>
      oldDelegate.t != t;
}

class NomzoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  const NomzoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.color,
    this.borderColor,
    this.borderRadius = 20,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? NomzoColors.bgCard,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? NomzoColors.borderPurple,
          width: 1.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            offset: const Offset(0, 5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: () {
          SoundService.instance.play(SfxType.tap);
          onTap!();
        },
        child: box,
      ),
    );
  }
}

enum NomzoButtonStyle { orange, yellow, purple, green, red, cyan }

class NomzoButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final String? emoji;
  final VoidCallback? onPressed;
  final NomzoButtonStyle style;
  final double height;
  final bool expand;
  final double fontSize;

  const NomzoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.emoji,
    this.style = NomzoButtonStyle.orange,
    this.height = 50,
    this.expand = true,
    this.fontSize = 15,
  });

  @override
  State<NomzoButton> createState() => _NomzoButtonState();
}

class _NomzoButtonState extends State<NomzoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    Color top, bottom, shadow, textColor;
    switch (widget.style) {
      case NomzoButtonStyle.yellow:
        top = NomzoColors.yellowLight;
        bottom = NomzoColors.yellow;
        shadow = NomzoColors.yellowDark;
        textColor = const Color(0xFF281242);
      case NomzoButtonStyle.purple:
        top = const Color(0xFF6B3EC4);
        bottom = const Color(0xFF47218C);
        shadow = const Color(0xFF281054);
        textColor = Colors.white;
      case NomzoButtonStyle.green:
        top = const Color(0xFF50F2B2);
        bottom = NomzoColors.emerald;
        shadow = NomzoColors.emeraldDark;
        textColor = const Color(0xFF0B3524);
      case NomzoButtonStyle.red:
        top = const Color(0xFFFF6E7D);
        bottom = NomzoColors.red;
        shadow = NomzoColors.redDark;
        textColor = Colors.white;
      case NomzoButtonStyle.cyan:
        top = const Color(0xFF7BE0FF);
        bottom = NomzoColors.cyan;
        shadow = NomzoColors.cyanDark;
        textColor = const Color(0xFF0A2A43);
      case NomzoButtonStyle.orange:
        top = NomzoColors.orangeLight;
        bottom = NomzoColors.orange;
        shadow = NomzoColors.orangeDark;
        textColor = const Color(0xFF230E00);
    }

    if (!enabled) {
      top = const Color(0xFF544370);
      bottom = const Color(0xFF3F3157);
      shadow = const Color(0xFF271D38);
      textColor = NomzoColors.textMuted;
    }

    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      transform: Matrix4.translationValues(0, _pressed && enabled ? 3 : 0, 0),
      height: widget.height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withValues(alpha: enabled ? 0.35 : 0.1),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: shadow,
            offset: Offset(0, _pressed && enabled ? 1 : 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.emoji != null) ...[
                Text(widget.emoji!, style: TextStyle(fontSize: widget.fontSize + 2)),
                const SizedBox(width: 6),
              ],
              if (widget.icon != null) ...[
                Icon(widget.icon, color: textColor, size: widget.fontSize + 4),
                const SizedBox(width: 6),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  color: textColor,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final gesture = GestureDetector(
      onTapDown: (_) => enabled ? setState(() => _pressed = true) : null,
      onTapUp: (_) => enabled ? setState(() => _pressed = false) : null,
      onTapCancel: () => enabled ? setState(() => _pressed = false) : null,
      onTap: enabled
          ? () {
              SoundService.instance.play(SfxType.tap);
              widget.onPressed!();
            }
          : null,
      child: content,
    );

    return widget.expand ? SizedBox(width: double.infinity, child: gesture) : gesture;
  }
}

class CurrencyPill extends StatelessWidget {
  final String emoji;
  final String value;
  final Color borderColor;
  final VoidCallback? onTap;

  const CurrencyPill({
    super.key,
    required this.emoji,
    required this.value,
    required this.borderColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: NomzoColors.bgDeep.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return GestureDetector(onTap: onTap, child: pill);
  }
}

class TopCurrencyBar extends StatelessWidget {
  final GameController controller;
  final VoidCallback? onProfileTap;
  final VoidCallback? onBoxesTap;
  final VoidCallback? onHintTap;

  const TopCurrencyBar({
    super.key,
    required this.controller,
    this.onProfileTap,
    this.onBoxesTap,
    this.onHintTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = controller.state;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          GestureDetector(
            onTap: onProfileTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [NomzoColors.orange, NomzoColors.yellow],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.avatarEmoji, style: const TextStyle(fontSize: 14)),
                  const SizedBox(width: 4),
                  Text(
                    'LV ${s.level}',
                    style: const TextStyle(
                      color: Color(0xFF1E0E38),
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 6,
              runSpacing: 4,
              children: [
                CurrencyPill(
                  emoji: '🪙',
                  value: '${s.coins}',
                  borderColor: NomzoColors.yellow,
                ),
                CurrencyPill(
                  emoji: '💎',
                  value: '${s.diamonds}',
                  borderColor: NomzoColors.cyan,
                  onTap: onBoxesTap,
                ),
                CurrencyPill(
                  emoji: '💡',
                  value: '${s.freeHints}',
                  borderColor: NomzoColors.emerald,
                  onTap: onHintTap,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MascotImage extends StatefulWidget {
  final String assetPath;
  final double size;
  final bool animate;

  const MascotImage({
    super.key,
    this.assetPath = 'assets/images/burger_mascot.png',
    this.size = 140,
    this.animate = true,
  });

  @override
  State<MascotImage> createState() => _MascotImageState();
}

class _MascotImageState extends State<MascotImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (widget.animate) _ctrl.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant MascotImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate && !_ctrl.isAnimating) {
      _ctrl.repeat(reverse: true);
    } else if (!widget.animate && _ctrl.isAnimating) {
      _ctrl.stop();
    }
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
      builder: (_, child) {
        final offset = widget.animate ? sin(_ctrl.value * pi) * -6.0 : 0.0;
        return Transform.translate(offset: Offset(0, offset), child: child);
      },
      child: Image.asset(
        widget.assetPath,
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Text(
          widget.assetPath.contains('treasure') ? '🎁' : '🍔',
          style: TextStyle(fontSize: widget.size * 0.58),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.4,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: NomzoColors.yellow,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
            ),
            child: Text(
              actionLabel!,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
