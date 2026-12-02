import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

export 'package:hugeicons/hugeicons.dart' show HugeIcons;

/// Every icon in the redesigned screens goes through here. Hugeicons only.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color,
    this.strokeWidth = 1.8,
  });

  final List<List<dynamic>> icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: HugeIcon(
        icon: icon,
        size: size,
        strokeWidth: strokeWidth,
        color: color ?? IconTheme.of(context).color,
      ),
    );
  }
}
