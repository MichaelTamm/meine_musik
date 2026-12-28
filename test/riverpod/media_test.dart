import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meine_musik/drift/database.dart';
import 'package:meine_musik/env.dart';
import 'package:meine_musik/model/IsSongPredicate.dart';
import 'package:meine_musik/model/Playlist.dart';
import 'package:meine_musik/riverpod/media.dart';
import 'package:meine_musik/riverpod/playlists.dart';
import 'package:meine_musik/services/CoverArtArchive.dart';
import 'package:meine_musik/services/MusicBrainz.dart';
import 'package:mocktail/mocktail.dart';

import '../testdata.dart';

void main() {
  late Directory tempCacheDir;
  late _MockMusicBrainz mockMusicBrainz;
  late _MockCoverArtArchive mockCoverArtArchive;

  setUpAll(() {
    registerFallbackValue(_FakeAlbum());
  });

  setUp(() async {
    tempCacheDir = await Directory.systemTemp.createTemp('meine_musik_media_test_');
    applicationCacheDirectory = tempCacheDir;
    mockMusicBrainz = _MockMusicBrainz();
    mockCoverArtArchive = _MockCoverArtArchive();
    musicBrainz = mockMusicBrainz;
    coverArtArchive = mockCoverArtArchive;
    riverpodContainer = ProviderContainer.test(overrides: [isSongPredicateProvider.overrideWith((_) async => IsSongPredicate())]);
  });

  tearDown(() async {
    await tempCacheDir.delete(recursive: true);
  });

  test('songThumbnail returns embedded cover without hitting the internet or waiting for albumBySongIdProvider', () async {
    final song = anAudioFile(id: 1, path: '/storage/emulated/0/Music/Album/Song1.mp3', album: 'Album');
    final albumsCompleter = Completer<Map<int, Album>>();
    final container = ProviderContainer.test(
      overrides: [
        isSongPredicateProvider.overrideWith((_) async => IsSongPredicate()),
        albumBySongIdProvider.overrideWith((_) => albumsCompleter.future),
      ],
    );
    when(() => nativeMethods.getAlbumCover(song.path)).thenAnswer((_) async => _jpegBytes);

    final result = await container.read(songThumbnailProvider(song).future);

    expect(result, equals(_jpegBytes));
    verifyNever(() => mockMusicBrainz.searchRelease(any()));
    verifyNever(() => mockCoverArtArchive.getAlbumCoverThumbnail(any(), releaseGroupMbid: any(named: 'releaseGroupMbid')));
  });

  test('songThumbnail fetches album cover from internet using the full album when embedded cover is missing', () async {
    final song1 = anAudioFile(id: 1, path: '/storage/emulated/0/Music/Album/Song1.mp3', album: 'Album', trackNumber: 1);
    final song2 = anAudioFile(id: 2, path: '/storage/emulated/0/Music/Album/Song2.mp3', album: 'Album', trackNumber: 2);
    when(() => nativeMethods.findAll()).thenAnswer((_) async => [song1, song2]);
    when(() => mockMusicBrainz.searchRelease(any())).thenAnswer(
      (_) async => const MusicBrainzRelease(mbid: 'abcdef12-3456-7890-abcd-ef1234567890', releaseGroupMbid: 'rg-mbid', songIds: '|1|2|'),
    );
    when(() => mockCoverArtArchive.getAlbumCoverThumbnail('abcdef12-3456-7890-abcd-ef1234567890', releaseGroupMbid: 'rg-mbid'))
        .thenAnswer((_) async => _jpegBytes);

    final results = await Future.wait([
      riverpodContainer.read(songThumbnailProvider(song1).future),
      riverpodContainer.read(songThumbnailProvider(song2).future),
    ]);

    expect(results, equals([_jpegBytes, _jpegBytes]));
    final capturedAlbum = verify(() => mockMusicBrainz.searchRelease(captureAny())).captured.single as Album;
    expect(capturedAlbum.map((song) => song.id), equals([1, 2]));
    verify(() => mockCoverArtArchive.getAlbumCoverThumbnail('abcdef12-3456-7890-abcd-ef1234567890', releaseGroupMbid: 'rg-mbid')).called(1);
  });

  test('songThumbnail falls back to embedded cover from another song of the album in sequence', () async {
    final song1 = anAudioFile(id: 1, path: '/storage/emulated/0/Music/Album/Song1.mp3', album: 'Album', trackNumber: 1);
    final song2 = anAudioFile(id: 2, path: '/storage/emulated/0/Music/Album/Song2.mp3', album: 'Album', trackNumber: 2);
    final song3 = anAudioFile(id: 3, path: '/storage/emulated/0/Music/Album/Song3.mp3', album: 'Album', trackNumber: 3);
    when(() => nativeMethods.findAll()).thenAnswer((_) async => [song1, song2, song3]);
    when(() => nativeMethods.getAlbumCover(song1.path)).thenAnswer((_) async => null);
    when(() => nativeMethods.getAlbumCover(song2.path)).thenAnswer((_) async => null);
    when(() => nativeMethods.getAlbumCover(song3.path)).thenAnswer((_) async => _jpegBytes);

    final result = await riverpodContainer.read(songThumbnailProvider(song1).future);

    expect(result, equals(_jpegBytes));
    verifyInOrder([
      () => nativeMethods.getAlbumCover(song1.path),
      () => nativeMethods.getAlbumCover(song2.path),
      () => nativeMethods.getAlbumCover(song3.path),
    ]);
    verifyNever(() => mockMusicBrainz.searchRelease(any()));
  });

  test('albumCoverThumbnail checks songs sequentially and stops at the first embedded cover', () async {
    final song1 = anAudioFile(id: 1, path: '/storage/emulated/0/Music/Album/Song1.mp3', album: 'Album', trackNumber: 1);
    final song2 = anAudioFile(id: 2, path: '/storage/emulated/0/Music/Album/Song2.mp3', album: 'Album', trackNumber: 2);
    final song3 = anAudioFile(id: 3, path: '/storage/emulated/0/Music/Album/Song3.mp3', album: 'Album', trackNumber: 3);
    final album = Album.fromNameAndSongs('Album', [song1, song2, song3]);
    final callOrder = <String>[];
    when(() => nativeMethods.getAlbumCover(any())).thenAnswer((invocation) async {
      final path = invocation.positionalArguments.single as String;
      callOrder.add('start:$path');
      await Future<void>.delayed(Duration.zero);
      callOrder.add('end:$path');
      return path == song2.path ? _jpegBytes : null;
    });

    final result = await riverpodContainer.read(albumCoverThumbnailProvider(album).future);

    expect(result, equals(_jpegBytes));
    expect(callOrder, equals(['start:${song1.path}', 'end:${song1.path}', 'start:${song2.path}', 'end:${song2.path}']));
    verifyNever(() => mockMusicBrainz.searchRelease(any()));
  });

  test('artistProvider reads directly from db when KuenstlerSongs has an mbid', () async {
    const expected = MusicBrainzArtist(mbid: '401c3991-b76b-499d-8082-9f2df958ef78', name: 'Phil Collins', type: 'Person');
    await db.musicBrainzArtists.insertOne(expected.toCompanion(true));
    final kuenstlerSongs = KuenstlerSongs('Phil Collins', [anAudioFile(artist: 'Phil Collins')], kuenstlerMbid: expected.mbid);

    final result = await riverpodContainer.read(artistProvider(kuenstlerSongs).future);

    expect(result, equals(expected));
    verifyNever(() => mockMusicBrainz.searchArtist(any(), any()));
  });
}

class _MockMusicBrainz extends Mock implements MusicBrainz {}

class _MockCoverArtArchive extends Mock implements CoverArtArchive {}

class _FakeAlbum extends Fake implements Album {}

final _jpegBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10]);
