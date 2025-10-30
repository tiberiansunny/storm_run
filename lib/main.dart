import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:game_storm_run/data/repositories/hive_player_profile_repository.dart';
import 'package:game_storm_run/domain/enums/control_type.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:game_storm_run/domain/entities/ship.dart';
import 'package:game_storm_run/presentation/cubit/game_cubit.dart';
import 'package:game_storm_run/presentation/cubit/game_state.dart';
import 'package:game_storm_run/presentation/flame/storm_run_game.dart';
import 'package:lottie/lottie.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GameCubit(HivePlayerProfileRepository()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        home: const MainGameScreen(),
      ),
    );
  }
}

class MainGameScreen extends StatefulWidget {
  const MainGameScreen({super.key});

  static final List<Ship> availableShips = [
    Ship(id: '1', name: 'The Arrow', speed: 300, maneuverability: 1.0),
    Ship(id: '2', name: 'The Tank', speed: 200, maneuverability: 0.7),
  ];

  @override
  State<MainGameScreen> createState() => _MainGameScreenState();
}

class _MainGameScreenState extends State<MainGameScreen> {
  late final StormRunGame _stormRunGame;

  @override
  void initState() {
    super.initState();
    _stormRunGame = StormRunGame(gameCubit: context.read<GameCubit>());
  }

  @override
  Widget build(BuildContext context) {
    final textController = TextEditingController()
      ..text = "Chapter 4.2: Knots. Input Settings. Refactoring";

    return Scaffold(
      body: BlocBuilder<GameCubit, GameState>(
        builder: (context, state) {
          return Stack(
            children: [
              GameWidget(game: _stormRunGame),

              if (state is GameInitial)
                HangarScreen(ships: MainGameScreen.availableShips),
              if (state is GameOver) GameOverScreen(message: state.message),

              Positioned(
                top: 40,
                left: 10,
                right: 10,
                child: TextField(
                  controller: textController,
                  style: const TextStyle(color: Colors.white, fontSize: 18),
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.yellow),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.white54),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class HangarScreen extends StatelessWidget {
  final List<Ship> ships;
  const HangarScreen({super.key, required this.ships});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Choose your ship',
            style: TextStyle(color: Colors.white, fontSize: 40),
          ),
          SizedBox(height: 20),
          ...ships.map(
            (ship) => ElevatedButton(
              onPressed: () {
                context.read<GameCubit>().startGame(ship);
              },
              child: Text('${ship.name} (Speed ${ship.speed})'),
            ),
          ),
          const SizedBox(height: 40),

          TextButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (BuildContext dialogContext) {
                  return const SettingsDialog();
                },
              );
            },
            child: const Text(
              'Settings',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class GameOverScreen extends StatelessWidget {
  final String message;
  const GameOverScreen({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Lottie.asset(
            'assets/animations/game_over.json',
            width: 200,
            height: 200,
          ),
          Text(
            message,
            style: const TextStyle(color: Colors.white, fontSize: 40),
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.yellow),
            onPressed: () {
              context.read<GameCubit>().restartGame();
            },
            child: const Text(
              'Restart',
              style: TextStyle(color: Colors.black, fontSize: 30),
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsDialog extends StatelessWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Control Settings'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: const Text('Tilt'),
            onTap: () {
              context.read<GameCubit>().changeControlType(ControlType.tilt);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            title: const Text('Swipe'),
            onTap: () {
              context.read<GameCubit>().changeControlType(ControlType.swipe);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
