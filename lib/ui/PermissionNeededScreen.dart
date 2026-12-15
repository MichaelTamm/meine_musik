import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../riverpod/media.dart';
import 'LoadingIndicator.dart';

class PermissionNeededScreen extends ConsumerWidget {
  const PermissionNeededScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiLevel = ref.watch(apiLevelProvider).value;
    if (apiLevel == null) {
      return const Scaffold(body: LoadingIndicator());
    }
    final permissionInstruction = switch (apiLevel) {
      < 33 => 'den Zugriff auf „Speicher“',
      _ => 'den Zugriff auf „Musik und Audio“',
    };
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.library_music_rounded, size: 64, color: theme.colorScheme.primary),
                  const SizedBox(height: 24),
                  Text('Zugriff auf Audiodateien erforderlich', style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  Text(
                    'Meine Musik spielt Musikdateien ab, die lokal auf deinem Gerät gespeichert sind. '
                    'Ohne Zugriff auf deine Audiodateien können keine Lieder, Alben oder Playlists geladen werden.\n\n'
                    'Bitte öffne die App-Einstellungen und erlaube unter „Berechtigungen“ $permissionInstruction.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: openAppSettings,
                    icon: const Icon(Icons.settings_rounded),
                    label: const Text('App-Einstellungen öffnen'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
