// ignore_for_file: deprecated_member_use
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

final randomizer = Random();

class DiceGameScreen extends StatefulWidget {
  const DiceGameScreen({
    super.key,
    required this.playerCount,
    required this.isVsComputer,
  });

  final int playerCount;
  final bool isVsComputer;

  @override
  State<DiceGameScreen> createState() => _DiceGameScreenState();
}

class _DiceGameScreenState extends State<DiceGameScreen> with TickerProviderStateMixin {
  // Game state
  late List<int> playerScores;
  late int currentPlayerIndex;
  late List<int> currentRollTotals;
  late List<List<int>> currentRoundDice; // Stores each player's dice this round
  late List<int> currentDiceValues;
  bool roundCompleted = false;
  String message = 'Ready to roll!';
  bool isRolling = false;

  // Win condition
  static const int pointsToWin = 5;

  // Animation & Sound
  late AnimationController _diceController;
  late Animation<double> _rotationAnimation;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _resetGame();

    // Dice roll animation (spinning effect)
    _diceController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _rotationAnimation = Tween<double>(begin: 0, end: 4 * pi).animate(
      CurvedAnimation(parent: _diceController, curve: Curves.fastOutSlowIn),
    );
  }

  void _resetGame() {
    playerScores = List.generate(widget.playerCount, (_) => 0);
    currentPlayerIndex = 0;
    currentRollTotals = List.generate(widget.playerCount, (_) => 0);
    currentRoundDice = List.generate(widget.playerCount, (_) => [1, 1]);
    currentDiceValues = [1, 1];
    roundCompleted = false;
    message = "Player 1's turn: Roll the Dice!";
  }

  String getPlayerName(int index) {
    if (widget.isVsComputer && index == 1) return 'Computer';
    return 'Player ${index + 1}';
  }

  Future<void> _playSound(String name) async {
    try {
      await _audioPlayer.play(AssetSource('assets/sounds/$name.mp3'));
    } catch (e) {
      // Silently fail if sound not found
    }
  }

  void rollDice() async {
    if (isRolling || roundCompleted) return;

    setState(() => isRolling = true);
    _diceController.forward(from: 0);
    await _playSound('dice_roll');

    final dice1 = randomizer.nextInt(6) + 1;
    final dice2 = randomizer.nextInt(6) + 1;
    final total = dice1 + dice2;

    await Future.delayed(const Duration(seconds: 5));

    setState(() {
      currentDiceValues = [dice1, dice2];
      currentRoundDice[currentPlayerIndex] = [dice1, dice2];
      currentRollTotals[currentPlayerIndex] = total;
      isRolling = false;
    });

    // Move to next player or end round
    if (currentPlayerIndex < widget.playerCount - 1) {
      setState(() {
        currentPlayerIndex++;
        message = "${getPlayerName(currentPlayerIndex)}'s turn: Roll the Dice!";
      });

      if (widget.isVsComputer && currentPlayerIndex == 1) {
        Future.delayed(const Duration(seconds: 5), _computerRoll);
      }
    } else {
      _calculateRoundWinner();
    }
  }

  void _computerRoll() {
    if (mounted && !roundCompleted && currentPlayerIndex == 1) {
      rollDice();
    }
  }

  void _calculateRoundWinner() async {
    await _playSound('round_win');
    roundCompleted = true;

    final maxTotal = currentRollTotals.reduce((a, b) => a > b ? a : b);
    final winners = <int>[];
    for (int i = 0; i < widget.playerCount; i++) {
      if (currentRollTotals[i] == maxTotal) winners.add(i);
    }

    if (winners.length == 1) {
      final winnerIndex = winners.first;
      playerScores[winnerIndex]++;
      message = "${getPlayerName(winnerIndex)} wins the round with $maxTotal!";

      // Check for game over
      if (playerScores[winnerIndex] >= pointsToWin) {
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) _showGameOverDialog(winnerIndex);
        return;
      }
    } else {
      message = "It's a tie! No points awarded.";
    }

    setState(() {});
  }

  void _showGameOverDialog(int winnerIndex) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text('Game Over!', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${getPlayerName(winnerIndex)}\nWINS THE GAME!',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ...List.generate(widget.playerCount, (i) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('${getPlayerName(i)}: ${playerScores[i]} points'),
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text('Back to Menu'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() => _resetGame());
            },
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  void startNewRound() {
    setState(() {
      roundCompleted = false;
      currentPlayerIndex = 0;
      currentRollTotals = List.generate(widget.playerCount, (_) => 0);
      currentRoundDice = List.generate(widget.playerCount, (_) => [1, 1]);
      currentDiceValues = [1, 1];
      message = "Player 1's turn: Roll the Dice!";
    });
  }

  @override
  void dispose() {
    _diceController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isComputerTurn = widget.isVsComputer && currentPlayerIndex == 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isVsComputer ? 'Player vs. Computer' : '${widget.playerCount}-Player Battle',
          style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 4,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Scores
              Padding(
                padding: const EdgeInsets.all(18),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).colorScheme.outline),
                  ),
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: List.generate(widget.playerCount, (i) {
                      final isCurrent = i == currentPlayerIndex && !roundCompleted;
                      final hasWon = playerScores[i] >= pointsToWin;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            getPlayerName(i),
                            style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                              fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                              color: isCurrent ? Theme.of(context).colorScheme.secondary : null,
                            ),
                          ),
                          Text(
                            '${playerScores[i]} / $pointsToWin',
                            style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                              fontWeight: hasWon ? FontWeight.bold : FontWeight.normal,
                              color: hasWon ? Colors.amber : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Dice Display
              if (!roundCompleted) ...[
                AnimatedBuilder(
                  animation: _rotationAnimation,
                  builder: (_, child) {
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(_rotationAnimation.value),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset('assets/images/dice-${currentDiceValues[0]}.png', width: 100, height: 100),
                          const SizedBox(width: 20),
                          Image.asset('assets/images/dice-${currentDiceValues[1]}.png', width: 100, height: 100),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 30),
                Text(
                  'Total: ${currentDiceValues[0] + currentDiceValues[1]}',
                  style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ] else ...[
                const Text('This Round\'s Results:', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  children: List.generate(widget.playerCount, (i) {
                    final dice = currentRoundDice[i];
                    final total = currentRollTotals[i];
                    final isWinner = total == currentRollTotals.reduce((a, b) => a > b ? a : b);
                    return Column(
                      children: [
                        Text(getPlayerName(i), style: TextStyle(fontWeight: isWinner ? FontWeight.bold : FontWeight.normal)),
                        Row(
                          children: [
                            Image.asset('assets/images/dice-${dice[0]}.png', width: 60, height: 60),
                            const SizedBox(width: 8),
                            Image.asset('assets/images/dice-${dice[1]}.png', width: 60, height: 60),
                          ],
                        ),
                        Text('$total', style: TextStyle(fontSize: 24, fontWeight: isWinner ? FontWeight.bold : FontWeight.normal)),
                      ],
                    );
                  }),
                ),
              ],

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(message, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
              ),

              const SizedBox(height: 40),

              // Action Button
              if (!roundCompleted)
                ElevatedButton.icon(
                  onPressed: isComputerTurn || isRolling ? null : rollDice,
                  icon: isRolling
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3))
                      : const Icon(Icons.refresh),
                  label: Text(
                    isComputerTurn ? 'Computer is rolling...' : 'ROLL DICE (${getPlayerName(currentPlayerIndex)})',
                    style: const TextStyle(fontSize: 20),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: startNewRound,
                  icon: const Icon(Icons.skip_next),
                  label: const Text('START NEXT ROUND', style: TextStyle(fontSize: 20)),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    backgroundColor: Theme.of(context).colorScheme.tertiary,
                    foregroundColor: Theme.of(context).colorScheme.onTertiary,
                  ),
                ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}