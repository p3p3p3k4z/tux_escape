import 'package:flutter/material.dart';

class HudItem extends StatelessWidget {
  final String label;
  final String value;

  const HudItem({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xfffe8019), // Gruvbox Orange
            fontSize: 12,
            fontFamily: 'monospace',
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xffebdbb2), // Gruvbox Light
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
