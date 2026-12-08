import 'package:flutter/material.dart';

import '../../core/services/app_settings.dart';

class SettingsScreen extends StatelessWidget {
  final AppSettings settings;

  const SettingsScreen({super.key, required this.settings});


Future<void> editPlayerName(BuildContext context) async {
  final name = await showDialog<String>(
    context: context,
    builder: (dialogContext) {
      return EditPlayerNameDialog(
        initialName: settings.playerName,
      );
    },
  );

  if (!context.mounted) return;

  if (name != null && name.trim().isNotEmpty) {
    await settings.setPlayerName(name.trim());
  }
}

  Widget sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget settingCard({
    required BuildContext context,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(children: children),
    );
  }

  Widget dropdown<T>({
    required BuildContext context,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final colors = Theme.of(context).colorScheme;

    return DropdownButton<T>(
      value: value,
      items: items,
      onChanged: onChanged,
      elevation: 0,
      focusColor: Colors.transparent,
      dropdownColor: colors.surface,
      borderRadius: BorderRadius.circular(12),
      style: TextStyle(color: colors.onSurface),
      iconEnabledColor: colors.onSurface,
      underline: const SizedBox.shrink(),
    );
  }

  void dismissDropdownFocus() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: settings,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // LANGUAGE
              sectionTitle(context, 'Language'),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: const Text('Language'),
                    trailing: dropdown<String>(
                      context: context,
                      value: settings.language,
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'sv', child: Text('Svenska')),
                        DropdownMenuItem(value: 'de', child: Text('Deutsch')),
                        DropdownMenuItem(value: 'ar', child: Text('العربية')),
                        DropdownMenuItem(value: 'es', child: Text('Español')),
                        DropdownMenuItem(value: 'fr', child: Text('Français')),
                        DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                        DropdownMenuItem(
                          value: 'nl',
                          child: Text('Nederlands'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          settings.setLanguage(value);
                          dismissDropdownFocus();
                        }
                      },
                    ),
                  ),
                ],
              ),

              // APPEARANCE
              sectionTitle(context, 'Appearance'),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: const Text('Appearance'),
                    trailing: dropdown<ThemeMode>(
                      context: context,
                      value: settings.themeMode,
                      items: const [
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text('Light'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text('Dark'),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text('System'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          settings.setTheme(value);
                          dismissDropdownFocus();
                        }
                      },
                    ),
                  ),
                ],
              ),

              // SOUND AND VIBRATION
              sectionTitle(context, 'Sound & vibration'),
              settingCard(
                context: context,
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_up),
                    title: const Text('Sound'),
                    value: settings.soundEnabled,
                    onChanged: settings.setSound,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.vibration),
                    title: const Text('Vibration'),
                    value: settings.vibrationEnabled,
                    onChanged: settings.setVibration,
                  ),
                ],
              ),

              // PROFILE
              sectionTitle(context, 'Profile'),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: Text(
                      settings.avatar,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: const Text('Player Name'),
                    subtitle: Text(settings.playerName),
                    trailing: const Icon(Icons.edit),
                    onTap: () => editPlayerName(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.face),
                    title: const Text('Avatar'),
                    trailing: dropdown<String>(
                      context: context,
                      value: settings.avatar,
                      items: const [
                        DropdownMenuItem(value: 'person', child: Text('👤')),
                        DropdownMenuItem(value: '😀', child: Text('😀')),
                        DropdownMenuItem(value: '😎', child: Text('😎')),
                        DropdownMenuItem(value: '🐱', child: Text('🐱')),
                        DropdownMenuItem(value: '🐼', child: Text('🐼')),
                        DropdownMenuItem(value: '🦊', child: Text('🦊')),
                        DropdownMenuItem(value: '🌟', child: Text('🌟')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          settings.setAvatar(value);
                          dismissDropdownFocus();
                        }
                      },
                    ),
                  ),
                ],
              ),

              // GAME PREFERENCES
              sectionTitle(context, 'Game Preferences'),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.style),
                    title: const Text('Card Back'),
                    trailing: dropdown<String>(
                      context: context,
                      value: settings.cardBack,
                      items: const [
                        DropdownMenuItem(
                          value: 'classic',
                          child: Text('Classic'),
                        ),
                        DropdownMenuItem(value: 'blue', child: Text('Blue')),
                        DropdownMenuItem(value: 'red', child: Text('Red')),
                        DropdownMenuItem(value: 'green', child: Text('Green')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          settings.setCardBack(value);
                          dismissDropdownFocus();
                        }
                      },
                    ),
                  ),
                ],
              ),

              // ACCESSIBILITY
              sectionTitle(context, 'Accessibility'),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    title: const Text('Text Size'),
                    subtitle: Slider(
                      value: settings.textScale,
                      min: 0.8,
                      max: 1.5,
                      divisions: 7,
                      label: '${(settings.textScale * 100).round()}%',
                      onChanged: settings.setTextScale,
                    ),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.contrast),
                    title: const Text('High Contrast'),
                    value: settings.highContrast,
                    onChanged: settings.setHighContrast,
                  ),
                ],
              ),

              // PRIVACY
              sectionTitle(context, 'Privacy'),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined),
                    title: const Text('Camera'),
                    subtitle: const Text(
                      'Camera access is requested when scanning QR codes.',
                    ),
                    trailing: const Icon(Icons.info_outline),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Camera'),
                          content: const Text('Camera info'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),

              // ABOUT
              sectionTitle(context, 'About'),
              settingCard(
                context: context,
                children: [
                  const ListTile(
                    leading: Icon(Icons.style),
                    title: Text('LocalPlay'),
                    subtitle: Text('Version 1.0.0'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: const Text('Licenses'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      showLicensePage(
                        context: context,
                        applicationName: 'LocalPlay',
                        applicationVersion: '1.0.0',
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About the app'),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'LocalPlay',
                        applicationVersion: '1.0.0',
                        applicationLegalese:
                            'A local multiplayer gaming experience.',
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30),

              Center(
                child: Text(
                  'LocalPlay ♥',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}

class EditPlayerNameDialog extends StatefulWidget {
  final String initialName;

  const EditPlayerNameDialog({
    super.key,
    required this.initialName,
  });

  @override
  State<EditPlayerNameDialog> createState() =>
      _EditPlayerNameDialogState();
}

class _EditPlayerNameDialogState extends State<EditPlayerNameDialog> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Player Name'),
      content: TextField(
        controller: controller,
        maxLength: 20,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Enter your name',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              controller.text.trim(),
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

