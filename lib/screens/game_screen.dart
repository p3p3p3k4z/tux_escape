import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../logic/game_controller.dart';
import '../widgets/hud_item.dart';
import '../widgets/game_over_overlay.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController controller;
  Timer? gameTimer;
  StreamSubscription? accelerometerSubscription;

  @override
  void initState() {
    super.initState();
    controller = GameController();
    startGame();
  }

  void startGame() {
    controller.startGame();

    accelerometerSubscription = accelerometerEvents.listen((AccelerometerEvent event) {
      if (mounted) controller.updateTuxPosition(event.x, event.y);
    });

    gameTimer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (mounted) controller.updateGame();
    });
    
    controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    accelerometerSubscription?.cancel();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff1d2021), // Gruvbox Hard Dark
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar with Pause and Back
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xffebdbb2)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: Icon(
                      controller.isPaused ? Icons.play_arrow : Icons.pause,
                      color: const Color(0xffd65d0e),
                      size: 30,
                    ),
                    onPressed: controller.togglePause,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  HudItem(label: "LOGS", value: controller.score.toString()),
                  HudItem(label: "VIDAS", value: controller.lives.toString()),
                  HudItem(label: "PROFUN", value: controller.depth.toString()),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Text("K_MÁXIMO: ${controller.highScore}", 
              style: const TextStyle(color: Color(0xff928374), fontSize: 12, fontFamily: 'monospace')),
            const SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  double scaleX = constraints.maxWidth / controller.boxWidth;
                  double scaleY = constraints.maxHeight / controller.boxHeight;
                  double scale = (scaleX < scaleY ? scaleX : scaleY).clamp(0.1, 1.0);
                  
                  double actualWidth = controller.boxWidth * scale;
                  double actualHeight = controller.boxHeight * scale;

                  return Center(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (details) {
                        RenderBox renderBox = context.findRenderObject() as RenderBox;
                        Offset localOffset = renderBox.globalToLocal(details.globalPosition);
                        
                        double boxLeft = (constraints.maxWidth - actualWidth) / 2;
                        double boxTop = (constraints.maxHeight - actualHeight) / 2;

                        double tapX = (localOffset.dx - boxLeft) / scale;
                        double tapY = (localOffset.dy - boxTop) / scale;

                        controller.shootToward(tapX, tapY);
                      },
                      child: Container(
                        width: actualWidth,
                        height: actualHeight,
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xff3c3836), width: 4),
                          color: const Color(0xff282828),
                        ),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Coordinate scaling
                            ...controller.backgroundBits.map((bit) => Positioned(
                              left: bit.x * scale,
                              top: bit.y * scale,
                              child: Text(bit.value, 
                                style: TextStyle(color: const Color(0xffebdbb2).withOpacity(0.05), fontSize: 12 * scale)),
                            )),

                            // Portal (Purple Swirl)
                            Positioned(
                              left: controller.portalX * scale,
                              top: controller.portalY * scale,
                              child: Container(
                                width: controller.portalSize * scale,
                                height: controller.portalSize * scale,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xffb16286).withOpacity(0.1), // Purple theme
                                ),
                                child: Icon(Icons.cyclone, color: const Color(0xffb16286), size: 40 * scale),
                              ),
                            ),

                            // Entities
                            ...controller.enemies.map((e) => Positioned(
                              left: e.x * scale, 
                              top: e.y * scale, 
                              child: SizedBox(
                                width: e.size * scale,
                                height: e.size * scale,
                                child: e.build()
                              )
                            )),
                            ...controller.powerups.map((pw) => Positioned(
                              left: pw.x * scale, 
                              top: pw.y * scale, 
                              child: SizedBox(
                                width: pw.size * 2 * scale,
                                height: pw.size * 2 * scale,
                                child: pw.build()
                              )
                            )),
                            ...controller.projectiles.map((p) => Positioned(
                              left: p.x * scale, 
                              top: p.y * scale, 
                              child: Container(
                                width: 15 * scale, 
                                height: 15 * scale, 
                                decoration: const BoxDecoration(color: Color(0xfffabd2f), shape: BoxShape.circle)
                              )
                            )),

                            // Player
                            Positioned(
                              left: controller.tuxX * scale,
                              top: controller.tuxY * scale,
                              child: Container(
                                width: controller.tuxSize * scale,
                                height: controller.tuxSize * scale,
                                decoration: BoxDecoration(
                                  border: controller.isShielded ? Border.all(color: const Color(0xff458588), width: 4 * scale) : null,
                                ),
                                child: Image.asset(
                                  'assets/sprites/tux.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (c, e, s) => Center(child: Text("🐧", style: TextStyle(fontSize: 40 * scale))),
                                ),
                              ),
                            ),
                            
                            if (controller.isPaused) 
                              Container(
                                color: const Color(0xff282828).withOpacity(0.6),
                                child: const Center(
                                  child: Text("PAUSA", 
                                    style: TextStyle(color: Color(0xffebdbb2), fontSize: 48, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
                                ),
                              ),

                            if (controller.isGameOver) 
                              Positioned.fill(
                                child: GameOverOverlay(depth: controller.depth, onRestart: controller.startGame)
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
