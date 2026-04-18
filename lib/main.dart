import 'package:flutter/material.dart';
import 'dart:math';

enum Difficulty { easy, medium, hard }

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Guessing Game',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: GuessingGame(),
    );
  }
}

class GuessingGame extends StatefulWidget {
  const GuessingGame({super.key});

  @override
  State<GuessingGame> createState() => _GuessingGameState();
}

class _GuessingGameState extends State<GuessingGame> {
  Difficulty _difficulty = Difficulty.easy;
  int _maxNumber = 50;
  int _maxAttempts = 10;
  int? _target;
  int _attemptsLeft = 0;
  String _status = 'Select difficulty and press New Game to start!';
  final TextEditingController _guessController = TextEditingController();
  final Random _random = Random();

  Map<Difficulty, int> get maxNums => {
    Difficulty.easy: 50,
    Difficulty.medium: 100,
    Difficulty.hard: 200,
  };

  Map<Difficulty, int> get maxAtts => {
    Difficulty.easy: 10,
    Difficulty.medium: 7,
    Difficulty.hard: 5,
  };

  void _newGame() {
    _maxNumber = maxNums[_difficulty]!;
    _maxAttempts = maxAtts[_difficulty]!;
    _target = _random.nextInt(_maxNumber) + 1;
    _attemptsLeft = _maxAttempts;
    _status = 'Guess a number between 1 and $_maxNumber ($_attemptsLeft attempts left)';
    _guessController.clear();
    setState(() {});
  }

  void _submitGuess() {
    if (_target == null) return;

    final guessStr = _guessController.text.trim();
    if (guessStr.isEmpty) return;

    final guess = int.tryParse(guessStr);
    if (guess == null || guess < 1 || guess > _maxNumber) {
      setState(() {
        _status = 'Invalid! Enter integer between 1 and $_maxNumber';
      });
      return;
    }

    _attemptsLeft--;

    if (guess == _target) {
      final usedAttempts = _maxAttempts - _attemptsLeft;
      setState(() {
        _status = '🎉 Correct! You guessed it in $usedAttempts / $_maxAttempts attempts.';
      });
    } else if (_attemptsLeft == 0) {
      setState(() {
        _status = '❌ Game Over! The number was $_target.';
      });
    } else {
      final hint = guess < _target! ? '📉 Too low!' : '📈 Too high!';
      setState(() {
        _status = '$hint ($_attemptsLeft / $_maxAttempts attempts left)';
      });
    }

    _guessController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🎮 Number Guessing Game'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Choose Difficulty:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    DropdownButton<Difficulty>(
                      value: _difficulty,
                      isExpanded: true,
                      onChanged: (Difficulty? newValue) {
                        if (newValue != null) {
                          setState(() {
                            _difficulty = newValue;
                          });
                        }
                      },
                      items: const [
                        DropdownMenuItem(
                          value: Difficulty.easy,
                          child: Text('Easy (1-50, 10 attempts)'),
                        ),
                        DropdownMenuItem(
                          value: Difficulty.medium,
                          child: Text('Medium (1-100, 7 attempts)'),
                        ),
                        DropdownMenuItem(
                          value: Difficulty.hard,
                          child: Text('Hard (1-200, 5 attempts)'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _newGame,
              icon: const Icon(Icons.refresh),
              label: const Text('New Game'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _guessController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                labelText: 'Enter your guess',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.quiz),
              ),
              onSubmitted: (_) => _submitGuess(),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitGuess,
                icon: const Icon(Icons.check),
                label: const Text('Submit Guess'),
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)),
              ),
              child: Text(
                _status,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
