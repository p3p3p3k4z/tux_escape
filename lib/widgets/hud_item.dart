import 'package:flutter/material.dart';

class HudItem extends StatelessWidget {
  final String label;
  final String value;

  const HudItem({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    // Dibujar etiquetas y valores de monitorización
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: Color(0xffb8bb26), 
            fontSize: 13,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xffebdbb2),
            fontSize: 26,
            fontWeight: FontWeight.w900,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
