import 'package:field_visits/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// A small icon with text in the same colour.
class IconLabel extends StatelessWidget {
  const IconLabel({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xs),
          Flexible(child: Text(label, style: TextStyle(color: color))),
        ],
      );
}
