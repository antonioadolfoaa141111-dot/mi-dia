import 'dart:ui';
import 'package:flutter/material.dart';

class TarjetaCristal extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? fondoColor;
  final Color? bordeColor;
  final double blur;
  final VoidCallback? onTap;

  const TarjetaCristal({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 22,
    this.fondoColor,
    this.bordeColor,
    this.blur = 14,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final contenido = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: padding,
          decoration: BoxDecoration(
            color: fondoColor ?? const Color.fromRGBO(255, 255, 255, 0.06),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color: bordeColor ?? const Color.fromRGBO(255, 255, 255, 0.12),
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return contenido;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        splashColor: const Color.fromRGBO(255, 255, 255, 0.08),
        highlightColor: const Color.fromRGBO(255, 255, 255, 0.04),
        child: contenido,
      ),
    );
  }
}
