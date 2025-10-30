// file: lib/presentation/flame/storm_run_game.dart

import 'dart:async';
import 'dart:math'; // <--- ВИПРАВЛЕНО: 'dart:math'
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../domain/entities/ship.dart';
import '../cubit/game_cubit.dart';
import '../cubit/game_state.dart';
import 'components/bonus_component.dart';
import 'components/obstacle_component.dart';
import 'components/player_component.dart';

class StormRunGame extends FlameGame with HasCollisionDetection {
      
  final GameCubit gameCubit;
  StormRunGame({required this.gameCubit});

  // --- "Мозок" керування ---
  double targetPlayerPositionX = 0.0;
  double _tiltInput = 0.0;
  
  late final StreamSubscription<AccelerometerEvent> _accelerometerSubscription;
  final _random = Random();
  
  // --- Головний ігровий цикл "Мозку" ---
  @override
  void update(double dt) {
    super.update(dt);
    if (!camera.isMounted) return;

    final state = gameCubit.state;

    // Керуємо станом гри (пауза/гра) та сценою
    if (state is GamePlaying) {
      // Якщо гравець ще не створений, створюємо його
      if (children.whereType<PlayerComponent>().isEmpty) {
        startGameScene(state.selectedShip);
      }
      paused = false;
    } else {
      // Якщо стан не ігровий, руйнуємо сцену
      if (children.whereType<PlayerComponent>().isNotEmpty) {
        endGameScene();
      }
      paused = true;
    }

    // Якщо гра на паузі, нічого не робимо далі
    if (paused) return;

    // Оновлюємо ціль для нахилу
    const tiltSensitivity = 3.5;
    targetPlayerPositionX += _tiltInput * tiltSensitivity * 150 * dt;
    
    final visibleRect = camera.visibleWorldRect;
    targetPlayerPositionX = targetPlayerPositionX.clamp(visibleRect.left + 25, visibleRect.right - 25);
  }

  // --- Методи життєвого циклу гри ---
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    targetPlayerPositionX = size.x / 2;
    await FlameAudio.audioCache.load('bonus_collect.mp3');

    // Налаштовуємо "слухача" акселерометра
    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      _tiltInput = event.x.clamp(-1, 1);
    });
  }
  
  @override
  void onRemove() {
    _accelerometerSubscription.cancel();
    super.onRemove();
  }

  // --- Методи для керування сценою ---
  void startGameScene(Ship ship) {
    children.where((c) => c is! CameraComponent).forEach((c) => c.removeFromParent());
    
    final player = PlayerComponent(gameCubit: gameCubit, selectedShip: ship);
    player.position = Vector2(size.x / 2, size.y - 100);
    targetPlayerPositionX = player.position.x;
    add(player);

    add(TimerComponent(period: 1.5, repeat: true, onTick: _spawnObstacle));
    add(TimerComponent(period: 3.0, repeat: true, onTick: _spawnBonus));
    
    add(TextComponent(text: 'Knots: 0', position: Vector2(10, 10)));
  }

  void endGameScene() {
    children.where((c) => c is! CameraComponent).forEach((c) => c.removeFromParent());
    add(TextComponent(text: 'Game Over', position: Vector2(10, 10)));
  }

  // --- Методи для спавну ---
  void _spawnObstacle() {
    final randomX = _random.nextDouble() * size.x;
    add(ObstacleComponent(position: Vector2(randomX, -50)));
  }

  void _spawnBonus() {
    final randomX = _random.nextDouble() * size.x;
    add(BonusComponent(position: Vector2(randomX, -20), radius: 20));
  }
}