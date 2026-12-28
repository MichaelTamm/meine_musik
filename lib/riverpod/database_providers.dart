import 'package:drift/drift.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../drift/database.dart';

part 'database_providers.g.dart';

@Riverpod(keepAlive: true)
Stream<List<Playlist>> playlistsDatabaseRecords(Ref _) {
  return db.playlists.select().watch();
}

@Riverpod(keepAlive: true)
Stream<List<PlaylistItem>> playlistItemsDatabaseRecords(Ref _) {
  return db.playlistItems.select().watch();
}

@Riverpod(keepAlive: true)
Stream<List<Favorite>> favoritesDatabaseRecords(Ref _) {
  return db.favorites.select().watch();
}

@Riverpod(keepAlive: true)
Stream<List<ArtistSearchResult>> artistSearchResultsDatabaseRecords(Ref _) {
  return db.artistSearchResults.select().watch();
}

@Riverpod(keepAlive: true)
Stream<List<MusicBrainzArtist>> musicBrainzArtistsDatabaseRecords(Ref _) {
  return db.musicBrainzArtists.select().watch();
}
