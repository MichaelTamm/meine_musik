// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(playlistsDatabaseRecords)
final playlistsDatabaseRecordsProvider = PlaylistsDatabaseRecordsProvider._();

final class PlaylistsDatabaseRecordsProvider extends $FunctionalProvider<AsyncValue<List<Playlist>>, List<Playlist>, Stream<List<Playlist>>>
    with $FutureModifier<List<Playlist>>, $StreamProvider<List<Playlist>> {
  PlaylistsDatabaseRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistsDatabaseRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistsDatabaseRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<Playlist>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<List<Playlist>> create(Ref ref) {
    return playlistsDatabaseRecords(ref);
  }
}

String _$playlistsDatabaseRecordsHash() => r'0558d8fc3403e08311f59f44a086e2f6c494bc55';

@ProviderFor(playlistItemsDatabaseRecords)
final playlistItemsDatabaseRecordsProvider = PlaylistItemsDatabaseRecordsProvider._();

final class PlaylistItemsDatabaseRecordsProvider
    extends $FunctionalProvider<AsyncValue<List<PlaylistItem>>, List<PlaylistItem>, Stream<List<PlaylistItem>>>
    with $FutureModifier<List<PlaylistItem>>, $StreamProvider<List<PlaylistItem>> {
  PlaylistItemsDatabaseRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'playlistItemsDatabaseRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$playlistItemsDatabaseRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<PlaylistItem>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<List<PlaylistItem>> create(Ref ref) {
    return playlistItemsDatabaseRecords(ref);
  }
}

String _$playlistItemsDatabaseRecordsHash() => r'c18c1a641cf2fc96367d9d1b3670b7bdf12b4db4';

@ProviderFor(favoritesDatabaseRecords)
final favoritesDatabaseRecordsProvider = FavoritesDatabaseRecordsProvider._();

final class FavoritesDatabaseRecordsProvider extends $FunctionalProvider<AsyncValue<List<Favorite>>, List<Favorite>, Stream<List<Favorite>>>
    with $FutureModifier<List<Favorite>>, $StreamProvider<List<Favorite>> {
  FavoritesDatabaseRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'favoritesDatabaseRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$favoritesDatabaseRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<Favorite>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<List<Favorite>> create(Ref ref) {
    return favoritesDatabaseRecords(ref);
  }
}

String _$favoritesDatabaseRecordsHash() => r'2478abd6942de49ea3634e471c485f142197add0';

@ProviderFor(artistSearchResultsDatabaseRecords)
final artistSearchResultsDatabaseRecordsProvider = ArtistSearchResultsDatabaseRecordsProvider._();

final class ArtistSearchResultsDatabaseRecordsProvider
    extends $FunctionalProvider<AsyncValue<List<ArtistSearchResult>>, List<ArtistSearchResult>, Stream<List<ArtistSearchResult>>>
    with $FutureModifier<List<ArtistSearchResult>>, $StreamProvider<List<ArtistSearchResult>> {
  ArtistSearchResultsDatabaseRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'artistSearchResultsDatabaseRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$artistSearchResultsDatabaseRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<ArtistSearchResult>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<List<ArtistSearchResult>> create(Ref ref) {
    return artistSearchResultsDatabaseRecords(ref);
  }
}

String _$artistSearchResultsDatabaseRecordsHash() => r'c9e1ee52b6e1c592023e0c4398aff2f6ad9106c5';

@ProviderFor(musicBrainzArtistsDatabaseRecords)
final musicBrainzArtistsDatabaseRecordsProvider = MusicBrainzArtistsDatabaseRecordsProvider._();

final class MusicBrainzArtistsDatabaseRecordsProvider
    extends $FunctionalProvider<AsyncValue<List<MusicBrainzArtist>>, List<MusicBrainzArtist>, Stream<List<MusicBrainzArtist>>>
    with $FutureModifier<List<MusicBrainzArtist>>, $StreamProvider<List<MusicBrainzArtist>> {
  MusicBrainzArtistsDatabaseRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'musicBrainzArtistsDatabaseRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$musicBrainzArtistsDatabaseRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<MusicBrainzArtist>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<List<MusicBrainzArtist>> create(Ref ref) {
    return musicBrainzArtistsDatabaseRecords(ref);
  }
}

String _$musicBrainzArtistsDatabaseRecordsHash() => r'c22f26e5dbbdf93be34480975ec0df31647c2197';
