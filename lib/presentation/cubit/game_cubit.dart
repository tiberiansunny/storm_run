import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_storm_run/domain/entities/player_profile.dart';
import 'package:game_storm_run/domain/entities/ship.dart';
import 'package:game_storm_run/domain/enums/control_type.dart';
import 'package:game_storm_run/domain/repositories/player_profile_repository.dart';
import 'package:game_storm_run/presentation/cubit/game_state.dart';

class GameCubit extends Cubit<GameState> {
  final PlayerProfileRepository profileRepository;

  Ship? _lastSelectedShip;

  int currentKnots = 0;

  GameCubit(this.profileRepository) : super(GameInitial());

  void startGame(Ship ship) {
    _lastSelectedShip = ship;
    currentKnots = 0;
    emit(GamePlaying(selectedShip: ship, knots: currentKnots));
  }

  void addBonus() {
    currentKnots++;
    emit(
      GamePlaying(
        selectedShip: (state as GamePlaying).selectedShip,
        knots: currentKnots,
      ),
    );
  }

  void restartGame() {
    if (_lastSelectedShip != null) {
      currentKnots = 0;
      emit(GamePlaying(selectedShip: _lastSelectedShip!, knots: currentKnots));
    }
  }

  void endGame(String message) async {
    final totalKnots = await _saveKnots(currentKnots);

    emit(GameOver('$message\nTotal knots: $totalKnots'));
  }

  Future<int> _saveKnots(int knotsToAdd) async {
    const playerId = 'player1';

    final oldProfile = await profileRepository.getPlayerProfile(playerId);
    final oldKnots = oldProfile?.knots ?? 0;

    final newProfile = PlayerProfile(
      id: playerId,
      knots: oldKnots + knotsToAdd,
    );

    await profileRepository.savePlayerProfile(newProfile);
    print('Saved new total knots: ${newProfile.knots}');

    return newProfile.knots;
  }

  Future<void> changeControlType(ControlType newType) async {
    const playerId = 'player1';

    final profile = await profileRepository.getPlayerProfile(playerId);

    final updatedProfile = PlayerProfile(
      id: playerId,
      knots: profile?.knots ?? 0,
      controlType: newType,
    );

    await profileRepository.savePlayerProfile(updatedProfile);
    print('Control type changed to: ${newType.name}');
  }
}
