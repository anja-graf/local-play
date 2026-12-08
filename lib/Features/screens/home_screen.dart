
import 'package:flutter/material.dart';
import 'package:localplay/core/services/app_settings.dart';

import 'settings_screen.dart';
import 'game_selection_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          settings: AppSettings.instance,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return AnimatedBuilder(
      animation: settings,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          body: SafeArea(
            child: Stack(
              children: [
                // Main home screen content
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/Home_logo.png',
                          width: 350,
                          fit: BoxFit.contain,
                        ),

                        const SizedBox(height: 50),

                        SizedBox(
                          width: double.infinity,
                          height: 58,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colors.secondary,
                              foregroundColor: colors.onSecondary,
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const GameSelectionScreen(),
                                ),
                              );
                            },
                            child: const Text(
                              'Host Game',
                              style: TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Player profile in the top-left corner
                Positioned(
                  top: 8,
                  left: 12,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(30),
                      onTap: () => openSettings(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 21,
                              backgroundColor: colors.primary,
                              child: settings.avatar == 'person'
                                  ? Icon(
                                      Icons.person,
                                      color: colors.onPrimary,
                                      size: 25,
                                    )
                                  : Text(
                                      settings.avatar,
                                      style: const TextStyle(fontSize: 23),
                                    ),
                            ),

                            const SizedBox(width: 9),

                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 140,
                              ),
                              child: Text(
                                settings.playerName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Settings button in the top-right corner
                Positioned(
                  top: 8,
                  right: 12,
                  child: IconButton(
                    icon: Icon(
                      Icons.settings,
                      size: 28,
                      color: colors.onSurface,
                    ),
                    tooltip: 'Settings',
                    onPressed: () => openSettings(context),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
