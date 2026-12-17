import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.sentences,
    this.textInputAction,
  });

  final String label;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final bool enabled;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) => TextField(
        onChanged: onChanged,
        enabled: enabled,
        maxLines: maxLines,
        textCapitalization: textCapitalization,
        textInputAction: textInputAction,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          alignLabelWithHint: maxLines > 1,
        ),
      );
}
