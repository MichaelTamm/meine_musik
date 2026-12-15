import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meine_musik/env.dart';
import 'package:meine_musik/riverpod/media.dart';
import 'package:meine_musik/ui/LoadingIndicator.dart';
import 'package:meine_musik/ui/PermissionNeededScreen.dart';
import 'package:meine_musik/ui/tabs/PlaylistsTab.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spot/spot.dart';

import '../widget_test_utils.dart';

class _FakeCanAccessAudioFiles extends CanAccessAudioFiles {
  _FakeCanAccessAudioFiles(this.initialValue);

  final bool? initialValue;

  @override
  bool? build() => initialValue;

  void setGranted(bool granted) {
    state = granted;
  }
}

void main() {
  testWidgets('PermissionNeededScreen opens app settings when button is tapped', (tester) async {
    const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
    var openSettingsCalled = false;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'openAppSettings') {
        openSettingsCalled = true;
        return true;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));

    await tester.startApp(riverpodOverrides: [canAccessAudioFilesProvider.overrideWith(() => _FakeCanAccessAudioFiles(false))]);

    spotText('Zugriff auf Audiodateien erforderlich').existsOnce();
    spotText('App-Einstellungen öffnen').existsOnce();

    await act.tap(spot<FilledButton>().spotText('App-Einstellungen öffnen'));
    await tester.pumpAndSettle();

    expect(openSettingsCalled, isTrue);
  });

  testWidgets('Shows "Musik und Audio" on Android 13+ (API level >= 33)', (tester) async {
    when(() => nativeMethods.getApiLevel()).thenAnswer((_) async => 33);
    await tester.startApp(riverpodOverrides: [canAccessAudioFilesProvider.overrideWith(() => _FakeCanAccessAudioFiles(false))]);

    spotText('erlaube unter „Berechtigungen“ den Zugriff auf „Musik und Audio“.', whole: false).existsOnce();
  });

  testWidgets('Shows "Speicher" on Android 12 and older (API level < 33)', (tester) async {
    when(() => nativeMethods.getApiLevel()).thenAnswer((_) async => 32);
    await tester.startApp(riverpodOverrides: [canAccessAudioFilesProvider.overrideWith(() => _FakeCanAccessAudioFiles(false))]);

    spotText('erlaube unter „Berechtigungen“ den Zugriff auf „Speicher“.', whole: false).existsOnce();
  });

  testWidgets('Shows LoadingIndicator while permission check is pending', (tester) async {
    await tester.startApp(riverpodOverrides: [canAccessAudioFilesProvider.overrideWith(() => _FakeCanAccessAudioFiles(null))]);
    spot<LoadingIndicator>().existsOnce();
    spot<PermissionNeededScreen>().doesNotExist();
    spot<PlaylistsTab>().doesNotExist();
  });

  testWidgets('Shows PermissionNeededScreen when permission is denied and switches to app when granted', (tester) async {
    final notifier = _FakeCanAccessAudioFiles(false);
    await tester.startApp(riverpodOverrides: [canAccessAudioFilesProvider.overrideWith(() => notifier)]);

    spot<PermissionNeededScreen>().existsOnce();
    spot<PlaylistsTab>().doesNotExist();

    notifier.setGranted(true);
    await tester.pumpAndSettle();

    spot<PermissionNeededScreen>().doesNotExist();
    spot<PlaylistsTab>().existsOnce();
    expect(riverpodContainer.read(canAccessAudioFilesProvider), isTrue);
  });
}
