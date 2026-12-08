import 'package:flutter/material.dart';
import '../../core/platform/platform_utils.dart';
import '../../core/theme/app_colors.dart';

/// Large golden 3D circular button.
class TasbeehButton extends StatefulWidget {
  final VoidCallback onTap;
  final String label;
  const TasbeehButton({super.key, required this.onTap, required this.label});

  @override
  State<TasbeehButton> createState() => _TasbeehButtonState();
}

class _TasbeehButtonState extends State<TasbeehButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final face = Container(
      width: 120,
      height: 120,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.3, -0.4),
          colors: [AppColors.goldLight, AppColors.gold, AppColors.goldDark],
          stops: [0.0, 0.55, 1.0],
        ),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withAlpha(120),
              blurRadius: _down ? 6 : 16,
              offset: Offset(0, _down ? 2 : 8)),
        ],
        border: Border.all(color: AppColors.goldLight, width: 2),
      ),
      child: Text(widget.label,
          style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.forest,
              decoration: TextDecoration.none)),
    );

    final child = PlatformUtils.isIOS
        ? face
        : Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: widget.onTap,
              child: face,
            ),
          );

    return GestureDetector(
      key: const Key('tap_button'),
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: PlatformUtils.isIOS ? widget.onTap : null,
      child: AnimatedScale(
        scale: _down ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 90),
        child: child,
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String semanticLabel;
  const RoundIconButton(
      {super.key,
      required this.icon,
      required this.onTap,
      required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [AppColors.emeraldLight, AppColors.emerald, AppColors.forest],
            ),
            border: Border.all(color: AppColors.gold, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withAlpha(110),
                  blurRadius: 8,
                  offset: const Offset(0, 4)),
            ],
          ),
          child: Icon(icon, color: AppColors.goldLight, size: 26),
        ),
      ),
    );
  }
}
