import 'package:flutter/material.dart';
import 'package:rolldice/dice_game_screen.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key});

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  // Options for player count, including the computer player (PvC = 2 players total)
  final List<int> playerOptions = [2, 4, 8];
  int selectedPlayers = 2; // Default to 2 players (PvP or PvC)
  bool vsComputer = false;

  void startGame() {
    // Navigate to the DiceGameScreen with the chosen settings
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DiceGameScreen(
          playerCount: vsComputer ? 2 : selectedPlayers, // PvC is always 2 human/computer players
          isVsComputer: vsComputer,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('RollDice Game', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: Center(
          child: Container(
            padding: const EdgeInsets.all(32.0),
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Choose Game Mode',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 30),
    
                // Vs. Computer Toggle
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Play against Computer (PvC)', style: TextStyle(fontSize: 14)),
                    Switch(
                      value: vsComputer,
                      onChanged: (value) {
                        setState(() {
                          vsComputer = value;
                          if (vsComputer) {
                            selectedPlayers = 2;
                          } else {
                            selectedPlayers = 2; 
                          }
                        });
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
    
                // Player Count Selection
                if (!vsComputer) ...[
                  Text('Number of Human Players', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  DropdownButton<int>(
                    value: selectedPlayers,
                    items: playerOptions
                        .map((count) => DropdownMenuItem(
                              value: count,
                              child: Text('$count Players'),
                            ))
                        .toList(),
                    onChanged: (int? newValue) {
                      setState(() {
                        selectedPlayers = newValue!;
                      });
                    },
                  ),
                ],
                
                const SizedBox(height: 40),
                
                ElevatedButton.icon(
                  onPressed: startGame,
                  icon: const Icon(Icons.casino_outlined),
                  label: Text(
                    vsComputer ? 'START VS. COMPUTER' : 'START $selectedPlayers PLAYER GAME',
                    style: const TextStyle(fontSize: 18),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    backgroundColor: Theme.of(context).colorScheme.secondary,
                    foregroundColor: Theme.of(context).colorScheme.onSecondary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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