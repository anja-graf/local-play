
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'uno_game.dart';

class UnoGameScreen extends StatefulWidget {
  const UnoGameScreen({super.key});

  @override
  State<UnoGameScreen> createState() => _UnoGameScreenState();
}

class _UnoGameScreenState extends State<UnoGameScreen> {
  UnoGame? game;

  int playerCount = 2;
  bool playAlone = true;
  bool winnerDialogShown = false;

  RobotDifficulty difficulty = RobotDifficulty.medium;

  // UNO countdown
  Timer? _unoTimer;
  int unoSecondsLeft = 4;

  @override
  void dispose() {
    _unoTimer?.cancel();
    super.dispose();
  }

  String getCardImage(UnoCard card) {
    if (card.isWild) {
      return card.value == '+4'
          ? 'assets/uno_cards/W4.png'
          : 'assets/uno_cards/WC.png';
    }

    final colorCode = {
      UnoColor.red: 'R',
      UnoColor.yellow: 'Y',
      UnoColor.green: 'G',
      UnoColor.blue: 'B',
    }[card.color]!;

    final valueCode = {
      'Skip': 'S',
      'Reverse': 'R',
      '+2': 'A2',
    }[card.value] ?? card.value;

    return 'assets/uno_cards/$colorCode$valueCode.png';
  }

  Widget cardFace(
    UnoCard card, {
    double width = 80,
    double height = 120,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        getCardImage(card),
        width: width,
        height: height,
        fit: BoxFit.fill,
      ),
    );
  }

  Widget cardBack() {
    return Container(
      width: 85,
      height: 125,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 3),
      ),
      child: const Center(
        child: Text(
          'UNO',
          style: TextStyle(
            color: Colors.red,
            fontSize: 27,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  void startGame() {
    _unoTimer?.cancel();

    setState(() {
      winnerDialogShown = false;
      unoSecondsLeft = 4;

      game = playAlone
          ? UnoGame(['You', 'Robot'], botPlayers: {1})
          : UnoGame(
              List.generate(
                playerCount,
                (i) => 'Player ${i + 1}',
              ),
            );
    });
  }

  Future<UnoColor?> chooseColor() {
    return showDialog<UnoColor>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Choose a colour'),
        content: Wrap(
          spacing: 12,
          children: [
            for (final color in [
              UnoColor.red,
              UnoColor.yellow,
              UnoColor.green,
              UnoColor.blue,
            ])
              GestureDetector(
                onTap: () => Navigator.pop(dialogContext, color),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: {
                      UnoColor.red: Colors.red,
                      UnoColor.yellow: Colors.yellow,
                      UnoColor.green: Colors.green,
                      UnoColor.blue: Colors.blue,
                    }[color],
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Starts a four-second window when a player has one card.
  void startUnoCountdown() {
    final current = game;

    if (current == null ||
        current.unoPlayerIndex == null ||
        current.unoCalled) {
      return;
    }

    _unoTimer?.cancel();

    setState(() {
      unoSecondsLeft = 4;
    });

    _unoTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (!mounted || game != current) {
          timer.cancel();
          return;
        }

        if (unoSecondsLeft > 1) {
          setState(() {
            unoSecondsLeft--;
          });
        } else {
          timer.cancel();
          _unoTimer = null;

          // The player did not call UNO in time.
          if (current.unoPlayerIndex != null &&
              !current.unoCalled) {
            setState(() {
              current.catchUno(current.currentPlayer);
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(current.message),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 2),
              ),
            );

            scheduleRobotTurn();
          }
        }
      },
    );
  }

  void announceUno() {
    final current = game;

    if (current == null ||
        current.unoPlayerIndex == null ||
        current.unoCalled) {
      return;
    }

    _unoTimer?.cancel();
    _unoTimer = null;

    setState(() {
      current.callUno(current.unoPlayerIndex!);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'UNO! 🎉',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.orange,
      ),
    );

    scheduleRobotTurn();
  }

  void catchUno() {
    final current = game;

    if (current == null ||
        current.unoPlayerIndex == null ||
        current.unoCalled) {
      return;
    }

    _unoTimer?.cancel();
    _unoTimer = null;

    setState(() {
      current.catchUno(current.currentPlayer);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(current.message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.red,
      ),
    );

    scheduleRobotTurn();
  }

  Future<void> playHumanCard(UnoCard card) async {
    final current = game;

    if (current == null ||
        current.winner != null ||
        current.activePlayer.isBot ||
        current.unoPlayerIndex != null && !current.unoCalled ||
        !current.canPlay(card)) {
      return;
    }

    UnoColor? chosenColor;

    if (card.isWild) {
      chosenColor = await chooseColor();

      if (!mounted || chosenColor == null || game != current) {
        return;
      }
    }

    final playerIndex = current.currentPlayer;

    setState(() {
      current.playCard(card, chosenColor: chosenColor);
    });

    if (current.winner != null) {
      showWinner(current.winner!);
      return;
    }

    // Give the player four seconds to call UNO.
    if (current.unoPlayerIndex == playerIndex &&
        !current.unoCalled) {
      startUnoCountdown();
    } else {
      scheduleRobotTurn();
    }
  }

  void drawHumanCard() {
    final current = game;

    if (current == null ||
        current.winner != null ||
        current.activePlayer.isBot ||
        current.unoPlayerIndex != null && !current.unoCalled) {
      return;
    }

    setState(() {
      current.drawCard();
    });

    scheduleRobotTurn();
  }

  UnoColor robotChooseColor(List<UnoCard> hand) {
    const colors = [
      UnoColor.red,
      UnoColor.yellow,
      UnoColor.green,
      UnoColor.blue,
    ];

    if (difficulty == RobotDifficulty.easy) {
      return colors[Random().nextInt(colors.length)];
    }

    var bestColor = colors.first;
    var highestCount = -1;

    for (final color in colors) {
      final count =
          hand.where((card) => card.color == color).length;

      if (count > highestCount) {
        highestCount = count;
        bestColor = color;
      }
    }

    return bestColor;
  }

  UnoCard robotChooseCard(List<UnoCard> cards) {
    final random = Random();

    if (difficulty == RobotDifficulty.easy) {
      return cards[random.nextInt(cards.length)];
    }

    final current = game!;
    final robot = current.activePlayer;

    int mediumScore(UnoCard card) {
      switch (card.value) {
        case '+4':
          return 6;
        case '+2':
          return 5;
        case 'Skip':
          return 4;
        case 'Reverse':
          return 3;
        case 'Wild':
          return 2;
        default:
          return 1;
      }
    }

    if (difficulty == RobotDifficulty.medium) {
      final sorted = List<UnoCard>.from(cards)
        ..sort(
          (a, b) => mediumScore(b).compareTo(mediumScore(a)),
        );

      return sorted.first;
    }

    final nextIndex = (current.currentPlayer +
            current.direction +
            current.players.length) %
        current.players.length;

    final opponent = current.players[nextIndex];

    int hardScore(UnoCard card) {
      int score = 0;

      score += robot.hand
              .where((c) => c.color == card.color)
              .length *
          2;

      if (opponent.hand.length <= 2) {
        if (card.value == 'Skip') score += 10;
        if (card.value == '+2') score += 12;
        if (card.value == '+4') score += 15;
      } else {
        if (card.value == 'Skip') score += 4;
        if (card.value == '+2') score += 5;
        if (card.value == '+4') score += 6;
      }

      if (card.isWild) score -= 3;

      return score;
    }

    final sorted = List<UnoCard>.from(cards)
      ..sort(
        (a, b) => hardScore(b).compareTo(hardScore(a)),
      );

    return sorted.first;
  }

  Future<void> scheduleRobotTurn() async {
    final current = game;

    if (current == null ||
        current.winner != null ||
        current.unoPlayerIndex != null && !current.unoCalled ||
        !current.activePlayer.isBot) {
      return;
    }

    final thinkingTime = switch (difficulty) {
      RobotDifficulty.easy => 500,
      RobotDifficulty.medium => 1100,
      RobotDifficulty.hard => 2000,
    };

    await Future.delayed(
      Duration(milliseconds: thinkingTime),
    );

    if (!mounted ||
        game != current ||
        current.winner != null ||
        current.unoPlayerIndex != null && !current.unoCalled ||
        !current.activePlayer.isBot) {
      return;
    }

    final robotIndex = current.currentPlayer;
    final robot = current.activePlayer;

    final playable = robot.hand
        .where((card) => current.canPlay(card))
        .toList();

    if (playable.isEmpty) {
      current.drawCard();
    } else {
      final selected = robotChooseCard(playable);

      current.playCard(
        selected,
        chosenColor: selected.isWild
            ? robotChooseColor(robot.hand)
            : null,
      );

      // The robot calls UNO automatically.
      if (robot.hand.length == 1 &&
          current.winner == null &&
          current.unoPlayerIndex == robotIndex) {
        current.callUno(robotIndex);
      }
    }

    if (!mounted || game != current) return;

    setState(() {});

    if (current.winner != null) {
      showWinner(current.winner!);
    } else if (current.activePlayer.isBot) {
      scheduleRobotTurn();
    }
  }

  void showWinner(String winner) {
    if (winnerDialogShown || !mounted) return;

    _unoTimer?.cancel();
    _unoTimer = null;

    winnerDialogShown = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('UNO! 🎉'),
        content: Text('$winner wins the game!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              startGame();
            },
            child: const Text('Play again'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _unoTimer?.cancel();

              setState(() {
                game = null;
                winnerDialogShown = false;
              });
            },
            child: const Text('Main menu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF125B37),
      appBar: AppBar(
        title: const Text(
          'LOCALPLAY UNO',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF65AC8A),
        actions: [
          if (game != null)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () {
                _unoTimer?.cancel();

                setState(() {
                  game = null;
                  winnerDialogShown = false;
                  unoSecondsLeft = 4;
                });
              },
            ),
        ],
      ),
      body: game == null ? homeScreen() : gameBoard(),
    );
  }

  Widget homeScreen() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.style, color: Colors.white, size: 95),
            const SizedBox(height: 12),
            const Text(
              'UNO',
              style: TextStyle(
                fontSize: 65,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 5,
              ),
            ),
            const Text(
              'PLAY WITH FRIENDS OR AGAINST A ROBOT',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 35),
            const Text(
              'Choose Game Mode',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('Solo vs Robot'),
                  selected: playAlone,
                  selectedColor: Colors.amber,
                  onSelected: (_) {
                    setState(() => playAlone = true);
                  },
                ),
                ChoiceChip(
                  label: const Text('Play with Friends'),
                  selected: !playAlone,
                  selectedColor: Colors.amber,
                  onSelected: (_) {
                    setState(() => playAlone = false);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (playAlone) ...[
              const Text(
                'Choose Robot Difficulty',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButton<RobotDifficulty>(
                value: difficulty,
                dropdownColor: const Color(0xFF0B4027),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
                items: const [
                  DropdownMenuItem(
                    value: RobotDifficulty.easy,
                    child: Text('Easy'),
                  ),
                  DropdownMenuItem(
                    value: RobotDifficulty.medium,
                    child: Text('Medium'),
                  ),
                  DropdownMenuItem(
                    value: RobotDifficulty.hard,
                    child: Text('Hard'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => difficulty = value);
                  }
                },
              ),
            ],
            if (!playAlone) ...[
              const Text(
                'Number of players',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              DropdownButton<int>(
                value: playerCount,
                dropdownColor: const Color(0xFF0B4027),
                style: const TextStyle(color: Colors.white, fontSize: 18),
                items: [2, 3, 4].map((number) {
                  return DropdownMenuItem(
                    value: number,
                    child: Text('$number players'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => playerCount = value ?? 2);
                },
              ),
            ],
            const SizedBox(height: 25),
            SizedBox(
              width: 230,
              height: 54,
              child: ElevatedButton(
                onPressed: startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'START GAME',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget cardHand(List<UnoCard> cards, bool isRobotTurn) {
    return SizedBox(
      height: 190,
      width: double.infinity,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = cards.length;

          if (count == 0) return const SizedBox();

          const cardWidth = 85.0;
          const cardHeight = 125.0;

          final spacing = count == 1
              ? 0.0
              : ((constraints.maxWidth - cardWidth) /
                      (count - 1))
                  .clamp(0.0, 55.0);

          final totalWidth = cardWidth + spacing * (count - 1);

          return Center(
            child: SizedBox(
              width: totalWidth,
              height: 180,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: List.generate(count, (index) {
                  final card = cards[index];

                  final playable = !isRobotTurn &&
                      !(game!.unoPlayerIndex != null &&
                          !game!.unoCalled) &&
                      game!.canPlay(card);

                  final angle = count == 1
                      ? 0.0
                      : (index - (count - 1) / 2) *
                          (0.45 / (count - 1));

                  return Positioned(
                    left: index * spacing,
                    bottom: 0,
                    child: Transform.rotate(
                      angle: angle,
                      alignment: Alignment.bottomCenter,
                      child: GestureDetector(
                        onTap: playable
                            ? () => playHumanCard(card)
                            : null,
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 200),
                          opacity: playable ? 1 : 0.55,
                          child: cardFace(
                            card,
                            width: cardWidth,
                            height: cardHeight,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget gameBoard() {
    final current = game!;

    final humanPlayer = current.players.firstWhere(
      (player) => !player.isBot,
    );

    final isRobotTurn = current.activePlayer.isBot;

    final humanIndex = current.players.indexOf(humanPlayer);

    final hasPendingUno =
        current.unoPlayerIndex != null && !current.unoCalled;

    final humanMustCallUno =
        hasPendingUno && current.unoPlayerIndex == humanIndex;

    final canCatchUno =
        hasPendingUno &&
        current.currentPlayer != current.unoPlayerIndex &&
        !isRobotTurn;

    return SafeArea(
      child: Column(
        children: [
          const SizedBox(height: 12),

          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: current.players.asMap().entries.map((entry) {
              final player = entry.value;
              final active = entry.key == current.currentPlayer;

              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: active ? Colors.amber : const Color(0xFF0B4027),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white54),
                ),
                child: Text(
                  '${player.isBot ? '🤖 ' : ''}'
                  '${player.name} (${player.hand.length})',
                  style: TextStyle(
                    color: active ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),

          Text(
            hasPendingUno
                ? 'CALL UNO NOW!'
                : isRobotTurn
                    ? 'ROBOT IS THINKING 🤖'
                    : 'YOUR TURN',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            current.message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70),
          ),

          // UNO countdown and buttons.
          if (hasPendingUno) ...[
            const SizedBox(height: 12),

            Text(
              '$unoSecondsLeft seconds left!',
              style: const TextStyle(
                color: Colors.amber,
                fontSize: 25,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (humanMustCallUno)
                  ElevatedButton.icon(
                    onPressed: announceUno,
                    icon: const Icon(Icons.campaign),
                    label: const Text('UNO!'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 14,
                      ),
                    ),
                  ),

                if (humanMustCallUno && canCatchUno)
                  const SizedBox(width: 12),

                if (canCatchUno)
                  ElevatedButton.icon(
                    onPressed: catchUno,
                    icon: const Icon(Icons.warning),
                    label: const Text('CATCH!'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25,
                        vertical: 14,
                      ),
                    ),
                  ),
              ],
            ),
          ],

          const Spacer(),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                children: [
                  const Text(
                    'DRAW PILE',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: isRobotTurn || hasPendingUno
                        ? null
                        : drawHumanCard,
                    child: cardBack(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${current.drawPile.length} cards',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),

              const SizedBox(width: 35),

              Column(
                children: [
                  const Text(
                    'DISCARD PILE',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  cardFace(
                    current.topCard,
                    width: 85,
                    height: 125,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Colour: ${current.activeColor.name.toUpperCase()}',
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ],
          ),

          const Spacer(),

          Text(
            isRobotTurn ? 'YOUR CARDS - ROBOT TURN' : 'YOUR CARDS',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          cardHand(humanPlayer.hand, isRobotTurn),

          const SizedBox(height: 8),

          ElevatedButton.icon(
            onPressed: isRobotTurn || hasPendingUno
                ? null
                : drawHumanCard,
            icon: const Icon(Icons.add),
            label: const Text('DRAW CARD'),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }
}
