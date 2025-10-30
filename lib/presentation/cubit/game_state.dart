import 'package:game_storm_run/domain/entities/ship.dart';

abstract class GameState {}

class GameInitial extends GameState {}

class GamePlaying extends GameState {
  final Ship selectedShip;
  final int knots;
  GamePlaying({required this.selectedShip, required this.knots});
}

class GameOver extends GameState {
  final String message;
  GameOver(this.message);
}
