import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo ufficiale Glufri renderizzato in formato vettoriale SVG puro.
class GlufriLogo extends StatelessWidget {
  final double size;
  final String? semanticsLabel;

  const GlufriLogo({
    super.key,
    this.size = 48,
    this.semanticsLabel,
  });

  static const String assetPath = 'assets/splash/logo.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticsLabel: semanticsLabel ?? 'Glufri',
    );
  }
}
