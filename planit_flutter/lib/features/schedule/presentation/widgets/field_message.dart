import 'package:flutter/material.dart';

/// A small hint below a form field.
class FieldMessage extends StatelessWidget {
  final String text;
  final Color color;

  const FieldMessage(this.text, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, left: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color),
      ),
    );
  }
}
