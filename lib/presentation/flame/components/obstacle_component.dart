import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:game_storm_run/presentation/flame/storm_run_game.dart';

class ObstacleComponent extends RectangleComponent 
with CollisionCallbacks, HasGameReference<StormRunGame>{
  final double _speed = 250;

  ObstacleComponent({required Vector2 position})
    : super(
        position: position,
        size: Vector2(50, 50),
        paint: Paint()..color = const Color(0xFF87CEEB),
      );

  @override
  void onLoad(){
    super.onLoad();
    add(RectangleHitbox());
  }    

  @override
  void update(double dt) {
    super.update(dt);
    position.y += _speed * dt;

    if (position.y > game.size.y) {
      removeFromParent();
    }
  }
}
