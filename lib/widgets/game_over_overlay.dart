import 'package:flutter/material.dart';

class GameOverOverlay extends StatelessWidget {
  final int depth;
  final VoidCallback onRestart;

  const GameOverOverlay({super.key, required this.depth, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    // Dibujar alerta de fallo crítico y opción de reinicio
    return Container(
      color: const Color(0xff1d2021).withOpacity(0.97),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Color(0xfffb4934), size: 100),
              const SizedBox(height: 20),
              const Text(
                "¡FALLO CRÍTICO!",
                style: TextStyle(
                  color: Color(0xfffb4934),
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                "EL KERNEL HA PANICADO\nPROFUNDIDAD ALCANZADA: $depth",
                style: const TextStyle(
                  color: Color(0xffebdbb2),
                  fontFamily: 'monospace',
                  height: 1.5,
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: ElevatedButton(
                  onPressed: onRestart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xfffb4934),
                    foregroundColor: const Color(0xff1d2021),
                    shape: const BeveledRectangleBorder(),
                    elevation: 10,
                  ),
                  child: const Text(
                    "REINICIAR_KERNEL",
                    style: TextStyle(fontWeight: FontWeight.w900, fontFamily: 'monospace', fontSize: 20),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
