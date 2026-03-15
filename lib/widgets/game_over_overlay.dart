import 'package:flutter/material.dart';

class GameOverOverlay extends StatelessWidget {
  final int depth;
  final VoidCallback onRestart;

  const GameOverOverlay({super.key, required this.depth, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff282828).withOpacity(0.95), // Gruvbox Dark
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "ERROR_CRÍTICO: KERNEL_PANIC",
              style: TextStyle(
                color: Color(0xffcc241d), // Gruvbox Red
                fontSize: 28,
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              "DATOS_PERDIDOS: PROFUNDIDAD_$depth",
              style: const TextStyle(
                color: Color(0xffebdbb2),
                fontFamily: 'monospace',
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: onRestart,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xfffb4934), // Gruvbox Bright Red
                foregroundColor: const Color(0xff282828),
                shape: const BeveledRectangleBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              child: const Text(
                "REINICIAR_SISTEMA",
                style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
