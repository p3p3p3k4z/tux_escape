import 'package:flutter/material.dart';

class Projectile {
  double x, y;
  double vx, vy;
  Color color;
  
  Projectile(this.x, this.y, {
    this.vx = 0, 
    this.vy = -10, 
    this.color = const Color(0xfffabd2f), // Default Yellow
  });
}
