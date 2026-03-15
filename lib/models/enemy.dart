import 'dart:math';
import 'package:flutter/material.dart';

abstract class Enemy {
  double x, y, size;
  double vx, vy;
  Enemy(this.x, this.y, this.size, {this.vx = 0, this.vy = 0});
  void update(double difficulty, double tx, double ty);
  Widget build();
}

class WindowsEnemy extends Enemy {
  double dashTimer = 0;
  WindowsEnemy(super.x, super.y, super.size, {super.vx, super.vy});
  
  @override
  void update(double d, double tx, double ty) {
    dashTimer += 0.05 * d;
    double currentSpeed = (sin(dashTimer * 2) + 1) * 3 * d;
    x += vx * currentSpeed;
    y += vy * currentSpeed;
  }
  
  @override
  Widget build() => Image.asset(
    'assets/sprites/windows.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: const Color(0xff458588), width: size, height: size), // Gruvbox Blue
  );
}

class NvidiaEnemy extends Enemy {
  double angle = 0;
  NvidiaEnemy(super.x, super.y, super.size, {super.vx, super.vy});
  
  @override
  void update(double d, double tx, double ty) {
    angle += 0.1 * d;
    x += vx * 3 * d + cos(angle) * 4;
    y += vy * 3 * d + sin(angle) * 4;
  }
  
  @override
  Widget build() => Image.asset(
    'assets/sprites/nvidia.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: const Color(0xff98971a), width: size, height: size), // Gruvbox Green
  );
}

class AppleEnemy extends Enemy {
  AppleEnemy(super.x, super.y, super.size, {super.vx, super.vy});
  
  @override
  void update(double d, double tx, double ty) {
    x += vx * 5 * d;
    y += vy * 5 * d;
  }
  
  @override
  Widget build() => Image.asset(
    'assets/sprites/apple.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: const Color(0xffa89984), width: size, height: size), // Gruvbox Grey
  );
}

class OracleEnemy extends Enemy {
  double pulse = 0;
  OracleEnemy(super.x, super.y, super.size, {super.vx, super.vy});
  
  @override
  void update(double d, double tx, double ty) {
    pulse += 0.05 * d;
    x += vx * 1.5 * d;
    y += vy * 1.5 * d;
  }
  
  @override
  Widget build() {
    double currentSize = size * (1 + sin(pulse) * 0.2);
    return Image.asset(
      'assets/sprites/oracle.png',
      width: currentSize,
      height: currentSize,
      fit: BoxFit.contain,
      errorBuilder: (c, e, s) => Container(color: const Color(0xffcc241d), width: currentSize, height: currentSize), // Gruvbox Red
    );
  }
}

class BlobEnemy extends Enemy {
  int life = 100;
  BlobEnemy(super.x, super.y, super.size, {super.vx, super.vy});
  
  @override
  void update(double d, double tx, double ty) {
    life--;
    if (life < 0) life = 100;
    x += vx * d + sin(life * 0.1) * 2;
    y += vy * d + cos(life * 0.1) * 2;
  }
  
  @override
  Widget build() => Opacity(
    opacity: (sin(life * 0.2) + 1) / 2,
    child: Image.asset(
      'assets/sprites/blob.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (c, e, s) => Container(
        color: const Color(0xfffabd2f), // Gruvbox Yellow
        width: size,
        height: size,
        decoration: const BoxDecoration(shape: BoxShape.circle),
      ),
    ),
  );
}

class IAEnemy extends Enemy {
  IAEnemy(super.x, super.y, super.size, {super.vx, super.vy});
  
  @override
  void update(double d, double tx, double ty) {
    double dx = tx - x;
    double dy = ty - y;
    double dist = sqrt(dx * dx + dy * dy);
    if (dist > 0) {
      x += (dx / dist) * 2.5 * d;
      y += (dy / dist) * 2.5 * d;
    }
  }
  
  @override
  Widget build() => Image.asset(
    'assets/sprites/robot.png',
    width: size,
    height: size,
    fit: BoxFit.contain,
    errorBuilder: (c, e, s) => Container(color: const Color(0xffebdbb2), width: size, height: size), // Gruvbox Light
  );
}
