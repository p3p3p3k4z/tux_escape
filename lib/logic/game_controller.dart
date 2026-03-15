import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

import '../models/enemy.dart';
import '../models/powerup.dart';
import '../models/projectile.dart';
import '../models/binary_bit.dart';

class GameController extends ChangeNotifier {
  // Game states
  bool isGameOver = false;
  bool isPaused = false;
  int score = 0;
  int lives = 3;
  int depth = 1;
  int highScore = 0;

  // Character positions
  double tuxX = 0;
  double tuxY = 0;
  double tuxSize = 60.0;
  bool isShielded = false;
  bool isShootingEnabled = false;
  int attackLevel = 0;
  double speedMultiplier = 1.0;
  double inertiaX = 0;
  double inertiaY = 0;

  // Portal position
  double portalX = 0;
  double portalY = 0;
  double portalSize = 60.0;

  // Calibration
  double offsetX = 0;
  double offsetY = 0;

  // Game area constraints
  double boxWidth = 600.0;
  double boxHeight = 800.0;

  // Entities
  List<Enemy> enemies = [];
  List<Powerup> powerups = [];
  List<Projectile> projectiles = [];
  final List<Projectile> projectilePool = [];

  // Background
  List<BinaryBit> backgroundBits = [];

  int frameCount = 0;
  double baseSpawnRate = 60;

  // Audio Players
  final AudioPlayer sfxPlayer = AudioPlayer();
  final AudioPlayer musicPlayer = AudioPlayer();

  final List<Color> gruvboxColors = [
    const Color(0xfffabd2f), // Yellow
    const Color(0xfffe8019), // Orange
    const Color(0xff458588), // Blue
    const Color(0xffb16286), // Purple
    const Color(0xff8ec07c), // Aqua
    const Color(0xfffb4934), // Red
  ];

  GameController() {
    loadHighScore();
    initParallax();
    randomizePortal();
  }

  void togglePause() {
    isPaused = !isPaused;
    if (isPaused) {
      musicPlayer.pause();
    } else {
      musicPlayer.resume();
    }
    notifyListeners();
  }

  void playMusic() async {
    try {
      await musicPlayer.setReleaseMode(ReleaseMode.loop);
      await musicPlayer.play(AssetSource('audio/music.wav'), volume: 0.5);
    } catch (e) {}
  }

  void stopMusic() {
    musicPlayer.stop();
  }

  void randomizePortal() {
    Random r = Random();
    portalX = r.nextDouble() * (boxWidth - portalSize);
    portalY = r.nextDouble() * (boxHeight - portalSize);
    if (dist(portalX, portalY, boxWidth/2, boxHeight/2) < 150) {
      randomizePortal();
    }
  }

  double dist(double x1, double y1, double x2, double y2) {
    return sqrt(pow(x2 - x1, 2) + pow(y2 - y1, 2));
  }

  void initParallax() {
    Random r = Random();
    backgroundBits.clear();
    for (int i = 0; i < 100; i++) {
      backgroundBits.add(BinaryBit(
        r.nextDouble() * boxWidth,
        r.nextDouble() * boxHeight,
        r.nextDouble() * 2 + 1,
        r.nextInt(2).toString(),
      ));
    }
  }

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt('high_score') ?? 0;
    notifyListeners();
  }

  Future<void> saveHighScore() async {
    if (depth > highScore) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('high_score', depth);
      highScore = depth;
      notifyListeners();
    }
  }

  void playSound(String fileName) async {
    try {
      await sfxPlayer.play(AssetSource('audio/$fileName'));
    } catch (e) {}
  }

  void startGame() {
    tuxX = boxWidth / 2 - tuxSize / 2;
    tuxY = boxHeight / 2 - tuxSize / 2;
    lives = 3;
    score = 0;
    depth = 1;
    isGameOver = false;
    isPaused = false;
    isShielded = false;
    isShootingEnabled = false;
    attackLevel = 0;
    speedMultiplier = 1.0;
    inertiaX = 0;
    inertiaY = 0;
    enemies.clear();
    powerups.clear();
    projectiles.clear();
    randomizePortal();
    playMusic();
    notifyListeners();
  }

  void updateTuxPosition(double eventX, double eventY) {
    if (isGameOver || isPaused) return;

    // Fixed sensitivity logic
    // We use a high base sensitivity and multiply by speedMultiplier
    // We avoid diverging code paths between modes to prevent the "heavy" feeling
    double sensitivityGain = 12.0 * speedMultiplier; 
    
    double adjustedX = eventX - offsetX;
    double adjustedY = eventY - offsetY;

    // Unified motion: direct response with subtle momentum damping
    double targetVX = -adjustedX * sensitivityGain;
    double targetVY = adjustedY * sensitivityGain;

    // Smoothler interpolation (lerping toward target)
    tuxX += targetVX;
    tuxY += targetVY;

    tuxX = tuxX.clamp(0.0, boxWidth - tuxSize);
    tuxY = tuxY.clamp(0.0, boxHeight - tuxSize);
    notifyListeners();
  }

  void updateGame() {
    if (isGameOver || isPaused) return;

    frameCount++;
    
    for (var bit in backgroundBits) {
      bit.y += bit.speed;
      if (bit.y > boxHeight) bit.y = -10;
    }

    double difficultyFactor = 1.0 + (depth * 0.05);
    double currentSpawnRate = (baseSpawnRate / difficultyFactor).clamp(10, 60);

    if (frameCount % currentSpawnRate.toInt() == 0) spawnEnemy();
    if (frameCount % 300 == 0) spawnPowerup();

    for (var p in List.from(projectiles)) {
      p.x += p.vx;
      p.y += p.vy;
      if (p.y < -50 || p.y > boxHeight + 50 || p.x < -50 || p.x > boxWidth + 50) {
        projectiles.remove(p);
        projectilePool.add(p);
      }
    }

    for (var e in List.from(enemies)) {
      e.update(difficultyFactor, tuxX, tuxY);
      if (e.y > boxHeight + 150 || e.y < -150 || e.x < -150 || e.x > boxWidth + 150) {
        enemies.remove(e);
      }

      if (Rect.fromLTWH(tuxX, tuxY, tuxSize, tuxSize)
          .overlaps(Rect.fromLTWH(e.x, e.y, e.size, e.size))) {
        if (isShielded) {
          isShielded = false;
          enemies.remove(e);
          playSound('shield_break.wav');
        } else {
          lives--;
          enemies.remove(e);
          playSound('hit.wav');
          if (lives <= 0) {
            isGameOver = true;
            stopMusic();
            saveHighScore();
            playSound('game_over.wav');
          }
        }
      }

      for (var p in List.from(projectiles)) {
        if (Rect.fromLTWH(e.x, e.y, e.size, e.size)
            .overlaps(Rect.fromLTWH(p.x, p.y, 20, 20))) {
          enemies.remove(e);
          projectiles.remove(p);
          projectilePool.add(p);
          score += 10;
          playSound('enemy_die.wav');
          break;
        }
      }
    }

    for (var pw in List.from(powerups)) {
      pw.y += 2 * difficultyFactor;
      if (pw.y > boxHeight) powerups.remove(pw);

      if (Rect.fromLTWH(tuxX, tuxY, tuxSize, tuxSize)
          .overlaps(Rect.fromLTWH(pw.x, pw.y, pw.size * 2, pw.size * 2))) {
        applyPowerup(pw.type);
        powerups.remove(pw);
        playSound('powerup.wav');
      }
    }

    if (Rect.fromLTWH(tuxX, tuxY, tuxSize, tuxSize)
        .overlaps(Rect.fromLTWH(portalX, portalY, portalSize, portalSize))) {
      nextLevel();
    }
    notifyListeners();
  }

  void nextLevel() {
    depth++;
    score += 100;
    randomizePortal();
    playSound('level_up.wav');
  }

  void spawnEnemy() {
    Random r = Random();
    int type = r.nextInt(6);
    double size = 50.0 + (depth * 1.5).clamp(0, 70);

    int edge = r.nextInt(4);
    double x, y, vx, vy;
    
    switch (edge) {
      case 0: x = r.nextDouble() * boxWidth; y = -size;
        vx = (r.nextDouble() - 0.5) * 4; vy = (r.nextDouble() * 3) + 2; break;
      case 1: x = r.nextDouble() * boxWidth; y = boxHeight;
        vx = (r.nextDouble() - 0.5) * 4; vy = -(r.nextDouble() * 3) - 2; break;
      case 2: x = -size; y = r.nextDouble() * boxHeight;
        vx = (r.nextDouble() * 3) + 2; vy = (r.nextDouble() - 0.5) * 4; break;
      default: x = boxWidth; y = r.nextDouble() * boxHeight;
        vx = -(r.nextDouble() * 3) - 2; vy = (r.nextDouble() - 0.5) * 4; break;
    }

    switch (type) {
      case 0: enemies.add(WindowsEnemy(x, y, size, vx: vx, vy: vy)); break;
      case 1: enemies.add(NvidiaEnemy(x, y, size, vx: vx, vy: vy)); break;
      case 2: enemies.add(AppleEnemy(x, y, size, vx: vx, vy: vy)); break;
      case 3: enemies.add(OracleEnemy(x, y, size * 1.5, vx: vx, vy: vy)); break;
      case 4: enemies.add(BlobEnemy(r.nextDouble() * boxWidth, r.nextDouble() * boxHeight, size, vx: vx, vy: vy)); break;
      case 5: enemies.add(IAEnemy(x, y, size, vx: vx, vy: vy)); break;
    }
  }

  void spawnPowerup() {
    Random r = Random();
    int type = r.nextInt(5);
    double x = r.nextDouble() * (boxWidth - 40);
    powerups.add(Powerup(x, -50, type));
  }

  void applyPowerup(int type) {
    switch (type) {
      case 0: isShielded = true; break;
      case 1: 
        attackLevel++; 
        isShootingEnabled = true; 
        break; 
      case 2: speedMultiplier = 1.9; break; // Slightly higher
      case 3: useUbuntuPower(); break;
      case 4: lives = (lives + 1).clamp(0, 5); break;
    }
  }

  void useUbuntuPower() {
    enemies.clear();
  }

  void shootToward(double tapX, double tapY) {
    if (isShootingEnabled && !isGameOver && !isPaused) {
      double startX = tuxX + tuxSize / 2;
      double startY = tuxY + tuxSize / 2;
      double dx = tapX - startX;
      double dy = tapY - startY;
      double dist = sqrt(dx * dx + dy * dy);
      
      if (dist > 0) {
        double vx = (dx / dist) * 15;
        double vy = (dy / dist) * 15;
        
        Color shootColor = gruvboxColors[(attackLevel - 1) % gruvboxColors.length];

        if (projectilePool.isNotEmpty) {
          var p = projectilePool.removeLast();
          p.x = startX; p.y = startY; p.vx = vx; p.vy = vy;
          p.color = shootColor;
          projectiles.add(p);
        } else {
          projectiles.add(Projectile(startX, startY, vx: vx, vy: vy, color: shootColor));
        }
        playSound('shoot.wav');
      }
    }
    notifyListeners();
  }

  void calibrate(double x, double y) {
    offsetX = x;
    offsetY = y;
    notifyListeners();
  }

  @override
  void dispose() {
    sfxPlayer.dispose();
    musicPlayer.dispose();
    super.dispose();
  }
}
