import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meine_musik/utils.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../drift/database.dart' hide Playlist;
import '../env.dart';
import '../model/AudioFile.dart';
import '../model/AudioFolder.dart';
import '../model/IsSongPredicate.dart';
import '../model/Playlist.dart';
import '../model/Song.dart';
import 'database_providers.dart';
import 'media.dart';

part 'playlists.g.dart';

@Riverpod(keepAlive: true)
Future<List<Playlist>> playlists(Ref ref) async {
  final (allSongs, favoriteSongs, manuallyCreatedPlaylists) = await Futures.tuple3(
    ref.watch(alleLiederProvider.future),
    ref.watch(favoritenProvider.future),
    ref.watch(manuallyCreatedPlaylistsProvider.future),
  );
  return [allSongs, favoriteSongs, ...manuallyCreatedPlaylists];
}

@Riverpod(keepAlive: true)
Future<AlleLieder> alleLieder(Ref ref) async {
  final (audioFiles, isSongPredicate) = await Futures.tuple2(
    ref.watch(localAudioFilesProvider.future),
    ref.watch(isSongPredicateProvider.future),
  );
  final allSongs = [...audioFiles.where(isSongPredicate.call)];
  return AlleLieder(allSongs);
}

@Riverpod(keepAlive: true)
Future<List<Album>> albums(Ref ref) async {
  final allSongs = await ref.watch(alleLiederProvider.future);
  final songsByAlbumName = allSongs.groupBy((it) => it.album);
  final albums = <Album>[];
  for (final mapEntry in songsByAlbumName.entries) {
    final name = mapEntry.key;
    // There might be multiple alben with the same name (e.g. "Greatest Hits") -- disambiguate by folder ...
    final songsByDir = mapEntry.value.groupBy((it) => it.dir);
    for (final songs in songsByDir.values) {
      final songs_ = IterableUtils(songs).sortBy((it) => it.trackNumber);
      for (int i = 0; i < songs_.length; ++i) {
        final song = songs_[i];
        if (song.trackNumber == 0) {
          song.trackNumber = i + 1;
        }
      }
      albums.add(Album.fromNameAndSongs(name, songs_));
    }
  }
  return albums;
}

@Riverpod(keepAlive: true)
Future<Map<int, Album>> albumBySongId(Ref ref) async {
  final albums = await ref.watch(albumsProvider.future);
  final albumBySongId = <int, Album>{};
  for (final album in albums) {
    for (final song in album) {
      albumBySongId[song.id] = album;
    }
  }
  return albumBySongId;
}

@Riverpod(keepAlive: true)
Future<Favoriten> favoriten(Ref ref) async {
  final (localAudioFilesById, favorites) = await Futures.tuple2(
    ref.watch(localAudioFilesByIdProvider.future),
    ref.watch(favoritesDatabaseRecordsProvider.future),
  );
  final favoriteSongs = <Song>[];
  for (final favorite in favorites) {
    final song = localAudioFilesById[favorite.songId];
    if (song != null) {
      favoriteSongs.add(song);
    }
  }
  return Favoriten(
    favoriteSongs,
    addSong: (Song song) async {
      await db.favorites.insertOne(FavoritesCompanion(songId: Value(song.id)));
    },
    removeSong: (Song song) async {
      await db.favorites.deleteWhere((t) => t.songId.equals(song.id));
    },
  );
}

@Riverpod(keepAlive: true)
Future<ManuallyCreatedPlaylist?> manuallyCreatedPlaylist(Ref ref, int playlistId) async {
  final playlists = await ref.watch(manuallyCreatedPlaylistsProvider.future);
  return playlists.firstWhereOrNull((it) => it.id == playlistId);
}

@Riverpod(keepAlive: true)
Future<List<ManuallyCreatedPlaylist>> manuallyCreatedPlaylists(Ref ref) async {
  final (localAudioFilesById, playlistRecords, playlistItemsRecords) = await Futures.tuple3(
    ref.watch(localAudioFilesByIdProvider.future),
    ref.watch(playlistsDatabaseRecordsProvider.future),
    ref.watch(playlistItemsDatabaseRecordsProvider.future),
  );
  final itemsByPlaylistId = playlistItemsRecords.groupBy((it) => it.playlistId);
  return playlistRecords.map((playlistRecord) {
    final playlistId = playlistRecord.id;
    final songs = <Song>[];
    for (final playlistItem in itemsByPlaylistId[playlistId] ?? const <PlaylistItem>[]) {
      final song = localAudioFilesById[playlistItem.songId];
      if (song != null) {
        songs.add(song);
      }
    }
    return ManuallyCreatedPlaylist(
      playlistId,
      playlistRecord.name,
      songs,
      setName: (String name) async {
        await (db.playlists.update()..where((t) => t.id.equals(playlistId))).write(PlaylistsCompanion(name: Value(name)));
        ref.invalidate(playlistsDatabaseRecordsProvider);
      },
      addSong: (Song song) async {
        await db.playlistItems.insertOne(PlaylistItemsCompanion(playlistId: Value(playlistId), songId: Value(song.id)));
        ref.invalidate(playlistItemsDatabaseRecordsProvider);
      },
      removeSong: (Song song) async {
        await db.playlistItems.deleteOne(PlaylistItemsCompanion(playlistId: Value(playlistId), songId: Value(song.id)));
        ref.invalidate(playlistItemsDatabaseRecordsProvider);
      },
      delete: () async {
        await db.playlists.deleteWhere((t) => t.id.equals(playlistId));
        ref.invalidate(playlistsDatabaseRecordsProvider);
        ref.invalidate(playlistItemsDatabaseRecordsProvider);
        if (ref.read(currentBookmarkTargetIdProvider) == playlistId) {
          ref.read(currentBookmarkTargetIdProvider.notifier).reset();
        }
      },
    );
  }).toList();
}

@Riverpod(keepAlive: true)
Future<IsSongPredicate> isSongPredicate(Ref ref) async {
  try {
    final configFile = File('${applicationDocumentsDirectory.path}/IsSongPredicate.config');
    final isSongPredicate = await IsSongPredicate.fromFile(configFile);
    return isSongPredicate;
  } catch (error, stack) {
    debugPrintStack(label: 'Failed to read IsSongPredicate.config: $error', stackTrace: stack);
    final fallback = IsSongPredicate();
    return fallback;
  }
}

Future<void> whitelistFolder(AudioFolder folder, WidgetRef ref) async {
  final oldIsSongPredicate = await ref.read(isSongPredicateProvider.future);
  final newIsSongPredicate = oldIsSongPredicate.whitelistFolder(folder);
  final configFile = File('${applicationDocumentsDirectory.path}/IsSongPredicate.config');
  await newIsSongPredicate.writeToFile(configFile);
  ref.invalidate(isSongPredicateProvider);
}

Future<void> blacklistFolder(AudioFolder folder, WidgetRef ref) async {
  final oldIsSongPredicate = await ref.read(isSongPredicateProvider.future);
  final newIsSongPredicate = oldIsSongPredicate.blacklistFolder(folder);
  final configFile = File('${applicationDocumentsDirectory.path}/IsSongPredicate.config');
  await newIsSongPredicate.writeToFile(configFile);
  ref.invalidate(isSongPredicateProvider);
}

Future<void> whitelistFile(AudioFile file, WidgetRef ref) async {
  final oldIsSongPredicate = await ref.read(isSongPredicateProvider.future);
  final newIsSongPredicate = oldIsSongPredicate.whitelistFile(file);
  final configFile = File('${applicationDocumentsDirectory.path}/IsSongPredicate.config');
  await newIsSongPredicate.writeToFile(configFile);
  ref.invalidate(isSongPredicateProvider);
}

Future<void> blacklistFile(AudioFile file, WidgetRef ref) async {
  final oldIsSongPredicate = await ref.read(isSongPredicateProvider.future);
  final newIsSongPredicate = oldIsSongPredicate.blacklistFile(file);
  final configFile = File('${applicationDocumentsDirectory.path}/IsSongPredicate.config');
  await newIsSongPredicate.writeToFile(configFile);
  ref.invalidate(isSongPredicateProvider);
}

/// The id of the manually created playlist, to which a song is added, when the bookmark button is pressed.
/// If id == null the bookmark target is the Favoriten playlist.
/// Initial value: null
@Riverpod(keepAlive: true)
class CurrentBookmarkTargetId extends _$CurrentBookmarkTargetId {
  @override
  int? build() => null;

  void reset() {
    state = build();
  }

  void set(Playlist playlist) {
    if (playlist is Favoriten) {
      state = null;
    } else if (playlist is ManuallyCreatedPlaylist) {
      state = playlist.id;
    } else {
      throw ArgumentError('$playlist is not a valid bookmark target');
    }
  }
}

@Riverpod()
Future<Playlist> currentBookmarkTarget(Ref ref) async {
  final currentBookmarkTargetId = ref.watch(currentBookmarkTargetIdProvider);
  if (currentBookmarkTargetId == null) {
    return ref.watch(favoritenProvider.future);
  }
  final (playlist, favoriten) = await Futures.tuple2(
    ref.watch(manuallyCreatedPlaylistProvider(currentBookmarkTargetId).future),
    ref.watch(favoritenProvider.future),
  );
  return playlist ?? favoriten;
}
