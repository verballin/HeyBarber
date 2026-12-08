import 'package:flutter/material.dart';

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.placeholder,
  });

  final String source;
  final BoxFit fit;
  final Widget? placeholder;

  bool get _isNetwork =>
      source.startsWith('http://') || source.startsWith('https://');
  bool get _isAsset => source.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final fallback = placeholder ?? const SizedBox.shrink();
    final value = source.trim();
    if (value.isEmpty) return fallback;
    if (_isAsset) {
      return Image.asset(
        value,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }
    if (_isNetwork) {
      return Image.network(
        value,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }
    return fallback;
  }
}
