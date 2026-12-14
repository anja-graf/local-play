import 'package:flutter/material.dart';
import 'package:localplay/l10n/localization.dart';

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
          appBar: AppBar(title: Text(context.l10n.settings)),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // LANGUAGE
              sectionTitle(context, context.l10n.language),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.language),
                    title: Text(context.l10n.language),
                    trailing: dropdown<String>(
                      context: context,
                      value: supportedLanguage(settings.language),
                      items: [
                        DropdownMenuItem(
                          value: 'system',
                          child: Text(context.l10n.systemDefault),
                        ),
                        for (final language in languageChoices.entries)
                          DropdownMenuItem(
                            value: language.key,
                            child: Text(language.value),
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
              sectionTitle(context, context.l10n.appearance),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(context.l10n.appearance),
                    trailing: dropdown<ThemeMode>(
                      context: context,
                      value: settings.themeMode,
                      items: [
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(context.l10n.light),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(context.l10n.dark),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(context.l10n.system),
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
              sectionTitle(context, context.l10n.soundVibration),
              settingCard(
                context: context,
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.volume_up),
                    title: Text(context.l10n.sound),
                    value: settings.soundEnabled,
                    onChanged: settings.setSound,
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.vibration),
                    title: Text(context.l10n.vibration),
                    value: settings.vibrationEnabled,
                    onChanged: settings.setVibration,
                  ),
                ],
              ),

              // PROFILE
              sectionTitle(context, context.l10n.profile),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: Text(
                      settings.avatar,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(context.l10n.playerName),
                    subtitle: Text(settings.playerName),
                    trailing: const Icon(Icons.edit),
                    onTap: () => editPlayerName(context),
                  ),
                  ListTile(
                    leading: const Icon(Icons.face),
                    title: Text(context.l10n.avatar),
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
              sectionTitle(context, context.l10n.gamePreferences),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.style),
                    title: Text(context.l10n.cardBack),
                    trailing: dropdown<String>(
                      context: context,
                      value: settings.cardBack,
                      items: [
                        DropdownMenuItem(
                          value: 'classic',
                          child: Text(context.l10n.classic),
                        ),
                        DropdownMenuItem(value: 'blue', child: Text(context.l10n.blue)),
                        DropdownMenuItem(value: 'red', child: Text(context.l10n.red)),
                        DropdownMenuItem(value: 'green', child: Text(context.l10n.green)),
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
              sectionTitle(context, context.l10n.accessibility),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    title: Text(context.l10n.textSize),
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
                    title: Text(context.l10n.highContrast),
                    value: settings.highContrast,
                    onChanged: settings.setHighContrast,
                  ),
                ],
              ),

              // PRIVACY
              sectionTitle(context, context.l10n.privacy),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.camera_alt_outlined),
                    title: Text(context.l10n.camera),
                    subtitle: Text(
                      context.l10n.cameraAccess,
                    ),
                    trailing: const Icon(Icons.info_outline),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(context.l10n.camera),
                          content: Text(context.l10n.cameraInfo),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(context.l10n.ok),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),

              // ABOUT
              sectionTitle(context, context.l10n.about),
              settingCard(
                context: context,
                children: [
                  ListTile(
                    leading: const Icon(Icons.style),
                    title: const Text('LocalPlay'),
                    subtitle: Text(context.l10n.version),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(context.l10n.licenses),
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
                    title: Text(context.l10n.aboutApp),
                    onTap: () {
                      showAboutDialog(
                        context: context,
                        applicationName: 'LocalPlay',
                        applicationVersion: '1.0.0',
                        applicationLegalese: context.l10n.appDescription,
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
      title: Text(context.l10n.playerName),
      content: TextField(
        controller: controller,
        maxLength: 20,
        autofocus: true,
        decoration: InputDecoration(
          hintText: context.l10n.enterName,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text(context.l10n.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              controller.text.trim(),
            );
          },
          child: Text(context.l10n.save),
        ),
      ],
    );
  }
}
