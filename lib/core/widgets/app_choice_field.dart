import 'package:field_visits/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Pick one of a few options, laid out as chips.
class AppChoiceField<T> extends StatelessWidget {
  const AppChoiceField({
    super.key,
    required this.label,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onSelected,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final List<T> options;
  final String Function(T option) labelOf;
  final T? selected;
  final ValueChanged<T> onSelected;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: InputDecoration(labelText: label, errorText: errorText),
        child: Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final option in options)
              ChoiceChip(
                label: Text(labelOf(option)),
                selected: option == selected,
                onSelected: enabled ? (_) => onSelected(option) : null,
              ),
          ],
        ),
      );
}
