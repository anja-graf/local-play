
import 'package:flutter/material.dart';

import 'games/uno_game_screen.dart';
import 'games/ludo_game_screen.dart';

void main() {
  runApp(const LocalPlayApp());
}

class LocalPlayApp extends StatelessWidget {
  const LocalPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LocalPlay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF125B37),
        ),
      ),
      home: const LocalPlayHomeScreen(),
    );
  }
}

class LocalPlayHomeScreen extends StatelessWidget {
  const LocalPlayHomeScreen({super.key});

  void openGame(BuildContext context, Widget game) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => game,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF125B37),

      appBar: AppBar(
        backgroundColor: const Color(0xFF0B4027),
        title: const Text(
          'LOCALPLAY',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        centerTitle: true,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              const Icon(
                Icons.sports_esports,
                size: 85,
                color: Colors.white,
              ),

              const SizedBox(height: 15),

              const Text(
                'LOCALPLAY',
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'Play together, anywhere.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 45),

              const Text(
                'CHOOSE YOUR GAME',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 25),

              // UNO GAME
              gameCard(
                context,
                title: 'UNO',
                description: 'Play cards and challenge your friends!',
                icon: Icons.style,
                color: const Color(0xFFE53935),
                onTap: () {
                  openGame(context, UnoGameScreen());
                },
              ),

              const SizedBox(height: 20),

              // LUDO GAME
              gameCard(
                context,
                title: 'LUDO',
                description: 'Roll the dice and race to the finish!',
                icon: Icons.casino,
                color: const Color(0xFFFFB300),
                onTap: () {
                  openGame(context, LudoGameScreen());
                },
              ),

              const SizedBox(height: 35),

              const Text(
                'More games coming soon!',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget gameCard(
    BuildContext context, {
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 350,
      child: Card(
        color: const Color(0xFF0B4027),
        elevation: 5,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),

        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,

          child: Padding(
            padding: const EdgeInsets.all(22),

            child: Row(
              children: [

                Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(18),
                  ),

                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 42,
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        description,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
