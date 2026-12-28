import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../env.dart';
import '../../model/Playlist.dart';
import '../../riverpod/database_providers.dart';
import '../../riverpod/player_state.dart';
import '../../riverpod/playlists.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../LoadingIndicator.dart';
import '../PlaylistActions.dart';
import '../PlaylistView.dart';
import '../Thumbnail.dart';

class KuenstlerTab extends ConsumerStatefulWidget {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey(debugLabel: '$KuenstlerTab.navigatorKey');

  static final viewDataProvider = FutureProvider<List<KuenstlerSongs>>((ref) async {
    final (allSongs, searchResults, artists) = await Futures.tuple3(
      ref.watch(alleLiederProvider.future),
      ref.watch(artistSearchResultsDatabaseRecordsProvider.future),
      ref.watch(musicBrainzArtistsDatabaseRecordsProvider.future),
    );
    final viewData = logic.groupSongsByKuenstler(allSongs, searchResults: searchResults, artists: artists);
    ref.keepAlive();
    return viewData;
  }, name: '$KuenstlerTab.viewDataProvider');

  static final selectedKuenstlerProvider = StateProvider<KuenstlerSongs?>((_) => null, name: '$KuenstlerTab.selectedKuenstlerProvider');

  @override
  ConsumerState<KuenstlerTab> createState() => _KuenstlerTabState();
}

class _KuenstlerTabState extends ConsumerState<KuenstlerTab> with AutomaticKeepAliveClientMixin<KuenstlerTab> {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // ... needed by AutomaticKeepAliveClientMixin
    final selectedKuenstler = ref.watch(KuenstlerTab.selectedKuenstlerProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, route) {
        if (didPop) {
          return;
        }
        if (selectedKuenstler != null) {
          KuenstlerTab.navigatorKey.currentState?.pop();
        } else {
          // TODO: display Toast: "Drücke die Zurück-Taste noch einmal, um die App zu beenden."
        }
      },
      child: Navigator(
        key: KuenstlerTab.navigatorKey,
        observers: [_UpdateSelectedKuenstlerObserver(context)],
        initialRoute: '/',
        onGenerateRoute: (settings) {
          if (settings.name == '/') {
            return MaterialPageRoute(builder: (_) => const _AlleKuenstlerOverview(), settings: settings);
          }
          throw ArgumentError('Unexpected settings: $settings');
        },
      ),
    );
  }
}

class _UpdateSelectedKuenstlerObserver extends NavigatorObserver {
  _UpdateSelectedKuenstlerObserver(this.context);

  final BuildContext context;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    debugPrint('[$runtimeType] didChangeTop: ${previousTopRoute?.settings} => ${topRoute.settings}');
    Future.microtask(() {
      if (topRoute.settings.name == '/') {
        riverpodContainer.read(KuenstlerTab.selectedKuenstlerProvider.notifier).state = null;
      } else {
        final args = topRoute.settings.arguments;
        if (args is KuenstlerSongs) {
          riverpodContainer.read(KuenstlerTab.selectedKuenstlerProvider.notifier).state = args;
        }
      }
    });
  }
}

class _AlleKuenstlerOverview extends ConsumerWidget {
  const _AlleKuenstlerOverview();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewDataAsync = ref.watch(KuenstlerTab.viewDataProvider);
    return viewDataAsync.when(
      skipLoadingOnRefresh: false,
      loading: LoadingIndicator.new,
      data: (data) => RefreshIndicator(
        onRefresh: () async {
          // [UX] Show refresh indicator for 300 ms ...
          await Future.delayed(Duration(milliseconds: 300));
          clearCaches();
        },
        child: ListView.builder(
          // With the default ListView physics, RefreshIndicator won't trigger
          // when the content is shorter than the viewport, therefore ...
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: data.length,
          itemBuilder: (context, index) {
            final kuenstlerSongs = data[index];
            return _KuenstlerListTile(kuenstlerSongs, onTap: () => openKuenstler(kuenstlerSongs));
          },
        ),
      ),
      // TODO: proper error handling
      error: (error, stack) => Container(),
    );
  }

  void openKuenstler(KuenstlerSongs kuenstlerSongs) {
    final navigator = KuenstlerTab.navigatorKey.currentState;
    if (navigator == null) {
      throw StateError('KuenstlerTab.navigatorKey.currentState == null');
    }
    navigator.push(
      MaterialPageRoute(
        settings: RouteSettings(name: '/${kuenstlerSongs.kuenstler}', arguments: kuenstlerSongs),
        builder: (_) => PlaylistView(kuenstlerSongs, close: () => KuenstlerTab.navigatorKey.currentState?.pop()),
      ),
    );
  }
}

class _KuenstlerListTile extends ConsumerWidget {
  _KuenstlerListTile(this.kuenstlerSongs, {required this.onTap})
    : kuenstler = kuenstlerSongs.kuenstler,
      super(key: Key(kuenstlerSongs.kuenstlerMbid.isNotEmpty ? kuenstlerSongs.kuenstlerMbid : kuenstlerSongs.kuenstler));

  final String kuenstler;
  final KuenstlerSongs kuenstlerSongs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (isFullySelected, isPartiallySelected) = ref.watch(
      currentPlaylistProvider.select((it) => (it.containsAllOf(kuenstlerSongs), it.containsOneOf(kuenstlerSongs))),
    );
    final backgroundColor = isFullySelected
        ? fullySelectedPlaylistBackground
        : isPartiallySelected
        ? partiallySelectedPlaylistBackground
        : Colors.transparent;
    return Material(
      color: backgroundColor,
      child: ListTile(
        contentPadding: EdgeInsets.only(left: 8),
        leading: Thumbnail.forKuenstler(kuenstlerSongs),
        title: Text(kuenstler, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          switch (kuenstlerSongs.length) {
            1 => '1 Lied (${formatPlaylistDuration(kuenstlerSongs.duration)})',
            _ => '${kuenstlerSongs.length} Lieder (${formatPlaylistDuration(kuenstlerSongs.duration)})',
          },
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PlaylistActions(kuenstlerSongs),
        onTap: () {
          debugPrint('tap on $_KuenstlerListTile for $kuenstler');
          onTap();
        },
      ),
    );
  }
}
