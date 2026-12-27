import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:meine_musik/drift/database.dart';
import 'package:meine_musik/env.dart';
import 'package:meine_musik/model/Playlist.dart';
import 'package:meine_musik/services/MeineMusikPigeonApi.dart';
import 'package:meine_musik/services/MusicBrainz.dart';

import '../RecordPlaybackHttpClient.dart';

void main() {
  test('$MusicBrainz.searchArtist (Anastacia)', () async {
    musicBrainz = MusicBrainz(RecordPlaybackHttpClient());
    final kuenstlerSongs = KuenstlerSongs('Anastacia', [
      AudioFile(
        id: 18250,
        path: '/storage/0000-0000/Musik/Anastacia - Pieces of a Dream/d1t01. Anastacia - I’m Outta Love.mp3',
        sizeInBytes: 4656721,
        title: 'I’m Outta Love',
        artist: 'Anastacia',
        album: 'Pieces of a Dream',
        trackNumber: 0,
        durationInMilliseconds: 245446,
      ),
      AudioFile(
        id: 18251,
        path: '/storage/0000-0000/Musik/Anastacia - Pieces of a Dream/d1t02. Anastacia - Not That Kind.mp3',
        sizeInBytes: 3727492,
        title: 'Not That Kind',
        artist: 'Anastacia',
        album: 'Pieces of a Dream',
        trackNumber: 0,
        durationInMilliseconds: 203519,
      ),
      AudioFile(
        id: 18252,
        path: '/storage/0000-0000/Musik/Anastacia - Pieces of a Dream/d1t03. Anastacia - Cowboys & Kisses.mp3',
        sizeInBytes: 5099883,
        title: 'Cowboys & Kisses',
        artist: 'Anastacia',
        album: 'Pieces of a Dream',
        trackNumber: 0,
        durationInMilliseconds: 278778,
      ),
    ]);
    final artist = await musicBrainz.searchArtist(kuenstlerSongs.kuenstler, kuenstlerSongs);
    expect(artist?.mbid, equals('d3b2bec4-b70e-460e-b433-a865ceac2de8'));
  });

  test('$MusicBrainz.searchReleaseByAlbum (No Angels - Elle´ments)', () async {
    musicBrainz = MusicBrainz(RecordPlaybackHttpClient());
    final album = Album.fromNameAndSongs('Elle´ments', [
      AudioFile(
        id: 18023,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/01 - No Angels - Daylight In Your Eyes.mp3',
        sizeInBytes: 3992338,
        title: 'Daylight In Your Eyes',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 210337,
      ),
      AudioFile(
        id: 18024,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/02 - No Angels - When The Angels Sing.mp3',
        sizeInBytes: 4330985,
        title: 'When The Angels Sing',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 222432,
      ),
      AudioFile(
        id: 18025,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/03 - No Angels - Promises Can Wait.mp3',
        sizeInBytes: 3745092,
        title: 'Promises Can Wait',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 201664,
      ),
      AudioFile(
        id: 18026,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/04 - No Angels - You Could Be The First.mp3',
        sizeInBytes: 3964784,
        title: 'You Could Be The First',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 204355,
      ),
      AudioFile(
        id: 18027,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/05 - No Angels - Cold As Ice.mp3',
        sizeInBytes: 4867209,
        title: 'Cold As Ice',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 246203,
      ),
      AudioFile(
        id: 18028,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/06 - No Angels - Rivers Of Joy.mp3',
        sizeInBytes: 3941740,
        title: 'Rivers Of Joy',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 208064,
      ),
      AudioFile(
        id: 18029,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/07 - No Angels - Be My Man (The Plan).mp3',
        sizeInBytes: 4209856,
        title: 'Be My Man (The Plan)',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 210755,
      ),
      AudioFile(
        id: 18030,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/08 - No Angels - Go Ahead And Take It.mp3',
        sizeInBytes: 3244798,
        title: 'Go Ahead And Take It',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 170291,
      ),
      AudioFile(
        id: 18031,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/09 - No Angels - Couldn´t Care Less.mp3',
        sizeInBytes: 4028192,
        title: 'Couldn´t Care Less',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 213890,
      ),
      AudioFile(
        id: 18032,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/10 - No Angels - Faith Can Move A Mountain.mp3',
        sizeInBytes: 4200965,
        title: 'Faith Can Move A Mountain',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 209005,
      ),
      AudioFile(
        id: 18033,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/11 - No Angels - Cry For You.mp3',
        sizeInBytes: 5612456,
        title: 'Cry For You',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 289122,
      ),
      AudioFile(
        id: 18034,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/12 - No Angels - Send Me Flowers.mp3',
        sizeInBytes: 4532526,
        title: 'Send Me Flowers',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 229093,
      ),
      AudioFile(
        id: 18035,
        path: '/storage/0000-0000/Musik/No Angels - Elle´ments/13 - No Angels - That´s The Reason.mp3',
        sizeInBytes: 3636383,
        title: 'That´s The Reason',
        artist: 'No Angels',
        album: 'Elle´ments',
        trackNumber: 0,
        durationInMilliseconds: 195761,
      ),
    ]);
    final release = await musicBrainz.searchRelease(album);
    expect(release?.mbid, equals('51ac4e7b-477e-4887-84fc-eee1f9fc1625'));
  });

  test('$MusicBrainz.searchReleaseByAlbum (Take That - Greatest Hits)', () async {
    musicBrainz = MusicBrainz(RecordPlaybackHttpClient());
    final album = Album.fromNameAndSongs('Greatest Hits', [
      AudioFile(
        id: 18038,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/01 - Take That - How Deep Is Your Love.mp3',
        sizeInBytes: 4373006,
        title: 'How Deep Is Your Love',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 223006,
      ),
      AudioFile(
        id: 18039,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/02 - Take That - Never Forget.mp3',
        sizeInBytes: 6964092,
        title: 'Never Forget',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 386115,
      ),
      AudioFile(
        id: 18040,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/03 - Take That - Back for Good.mp3',
        sizeInBytes: 4671830,
        title: 'Back for Good',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 243643,
      ),
      AudioFile(
        id: 18041,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/04 - Take That - Sure.mp3',
        sizeInBytes: 4038334,
        title: 'Sure',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 222876,
      ),
      AudioFile(
        id: 18042,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/05 - Take That - Love Ain’t Here Anymore.mp3',
        sizeInBytes: 4179152,
        title: 'Love Ain’t Here Anymore',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 231601,
      ),
      AudioFile(
        id: 18043,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/06 - Take That - Everything Changes.mp3',
        sizeInBytes: 4477162,
        title: 'Everything Changes',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 216006,
      ),
      AudioFile(
        id: 18044,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/07 - Take That - Babe.mp3',
        sizeInBytes: 5262045,
        title: 'Babe',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 296881,
      ),
      AudioFile(
        id: 18045,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/08 - Take That - Relight My Fire.mp3',
        sizeInBytes: 4794058,
        title: 'Relight My Fire',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 251010,
      ),
      AudioFile(
        id: 18046,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/09 - Take That - Pray.mp3',
        sizeInBytes: 4234694,
        title: 'Pray',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 225671,
      ),
      AudioFile(
        id: 18047,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/10 - Take That - Why Can’t I Wake Up With You.mp3',
        sizeInBytes: 4056209,
        title: 'Why Can’t I Wake Up With You',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 219297,
      ),
      AudioFile(
        id: 18048,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/11 - Take That - Could It Be Magic.mp3',
        sizeInBytes: 4072374,
        title: 'Could It Be Magic',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 211957,
      ),
      AudioFile(
        id: 18049,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/12 - Take That - A Million Love Songs.mp3',
        sizeInBytes: 4291586,
        title: 'A Million Love Songs',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 234317,
      ),
      AudioFile(
        id: 18050,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/13 - Take That - I Found Heaven.mp3',
        sizeInBytes: 4372606,
        title: 'I Found Heaven',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 244270,
      ),
      AudioFile(
        id: 18051,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/14 - Take That - It Only Takes a Minute.mp3',
        sizeInBytes: 4169468,
        title: 'It Only Takes a Minute',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 228649,
      ),
      AudioFile(
        id: 18052,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/15 - Take That - Once You’ve Tasted Love.mp3',
        sizeInBytes: 4289893,
        title: 'Once You’ve Tasted Love',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 225331,
      ),
      AudioFile(
        id: 18053,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/16 - Take That - Promises.mp3',
        sizeInBytes: 4304775,
        title: 'Promises',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 216946,
      ),
      AudioFile(
        id: 18054,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/17 - Take That - Do What U Like.mp3',
        sizeInBytes: 3600983,
        title: 'Do What U Like',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 189021,
      ),
      AudioFile(
        id: 18055,
        path: '/storage/emulated/0/Music/Take That - Greatest Hits/18 - Take That - Love Ain’t Here Anymore (U.S. version).mp3',
        sizeInBytes: 4418032,
        title: 'Love Ain’t Here Anymore (U.S. version)',
        artist: 'Take That',
        album: 'Greatest Hits',
        trackNumber: 0,
        durationInMilliseconds: 247431,
      ),
    ]);
    final release = await musicBrainz.searchRelease(album);
    expect(release?.mbid, equals('a4f1aecf-7bda-4120-a552-9afd8502a9da'));
  });

  test('$MusicBrainz.searchReleaseByAlbum (Michael Jackson - Number Ones)', () async {
    musicBrainz = MusicBrainz(RecordPlaybackHttpClient());
    final album = Album.fromNameAndSongs('Number Ones', [
      AudioFile(
        id: 19001,
        path: '/storage/emulated/0/Music/Michael Jackson - Number Ones/01 - Michael Jackson - Don\'t Stop \'Til You Get Enough.mp3',
        sizeInBytes: 0,
        title: "Don't Stop 'Til You Get Enough",
        artist: 'Michael Jackson',
        album: 'Number Ones',
        trackNumber: 1,
        durationInMilliseconds: 235000,
      ),
      AudioFile(
        id: 19002,
        path: '/storage/emulated/0/Music/Michael Jackson - Number Ones/02 - Michael Jackson - Rock with You.mp3',
        sizeInBytes: 0,
        title: 'Rock with You',
        artist: 'Michael Jackson',
        album: 'Number Ones',
        trackNumber: 2,
        durationInMilliseconds: 202000,
      ),
      AudioFile(
        id: 19003,
        path: '/storage/emulated/0/Music/Michael Jackson - Number Ones/03 - Michael Jackson - Billie Jean.mp3',
        sizeInBytes: 0,
        title: 'Billie Jean',
        artist: 'Michael Jackson',
        album: 'Number Ones',
        trackNumber: 3,
        durationInMilliseconds: 294000,
      ),
      AudioFile(
        id: 19004,
        path: '/storage/emulated/0/Music/Michael Jackson - Number Ones/04 - Michael Jackson - Beat It.mp3',
        sizeInBytes: 0,
        title: 'Beat It',
        artist: 'Michael Jackson',
        album: 'Number Ones',
        trackNumber: 4,
        durationInMilliseconds: 258000,
      ),
      AudioFile(
        id: 19005,
        path: '/storage/emulated/0/Music/Michael Jackson - Number Ones/05 - Michael Jackson - Thriller.mp3',
        sizeInBytes: 0,
        title: 'Thriller',
        artist: 'Michael Jackson',
        album: 'Number Ones',
        trackNumber: 5,
        durationInMilliseconds: 312000,
      ),
    ]);
    final release = await musicBrainz.searchRelease(album);
    expect(release?.mbid, equals('34cd85e2-38c6-435e-b243-76aa203b0aef'));
  });

  test('$MusicBrainz.searchReleaseByAlbum (The Beach Boys - California Girls)', () async {
    musicBrainz = MusicBrainz(RecordPlaybackHttpClient());
    final album = Album.fromNameAndSongs('California Girls', [
      AudioFile(
        id: 1000027159,
        path: "/storage/emulated/0/Music/The Beach Boys - California Girls/01 - The Beach Boys - Surfin' USA.mp3",
        sizeInBytes: 2854440,
        title: "Surfin' USA",
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 1,
        durationInMilliseconds: 148663,
      ),
      AudioFile(
        id: 1000027160,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/02 - The Beach Boys - California Girls.mp3',
        sizeInBytes: 3053671,
        title: 'California Girls',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 2,
        durationInMilliseconds: 155820,
      ),
      AudioFile(
        id: 1000027161,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/03 - The Beach Boys - Fun, Fun, Fun.mp3',
        sizeInBytes: 2409531,
        title: 'Fun, Fun, Fun',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 3,
        durationInMilliseconds: 123533,
      ),
      AudioFile(
        id: 1000027162,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/04 - The Beach Boys - I Get Around.mp3',
        sizeInBytes: 2622709,
        title: 'I Get Around',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 4,
        durationInMilliseconds: 133224,
      ),
      AudioFile(
        id: 1000027163,
        path: "/storage/emulated/0/Music/The Beach Boys - California Girls/05 - The Beach Boys - Wouldn't it Be Nice.mp3",
        sizeInBytes: 2787823,
        title: "Wouldn't it Be Nice",
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 5,
        durationInMilliseconds: 143673,
      ),
      AudioFile(
        id: 1000027164,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/06 - The Beach Boys - Good Vibrations.mp3',
        sizeInBytes: 4287373,
        title: 'Good Vibrations',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 6,
        durationInMilliseconds: 216790,
      ),
      AudioFile(
        id: 1000027165,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/07 - The Beach Boys - Sloop John B..mp3',
        sizeInBytes: 3551062,
        title: 'Sloop John B.',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 7,
        durationInMilliseconds: 176353,
      ),
      AudioFile(
        id: 1000027166,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/08 - The Beach Boys - Help Me, Rhonda.mp3',
        sizeInBytes: 3599741,
        title: 'Help Me, Rhonda',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 8,
        durationInMilliseconds: 187011,
      ),
      AudioFile(
        id: 1000027167,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/09 - The Beach Boys - Rock and Roll Music.mp3',
        sizeInBytes: 2846689,
        title: 'Rock and Roll Music',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 9,
        durationInMilliseconds: 147043,
      ),
      AudioFile(
        id: 1000027168,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/10 - The Beach Boys - Barbara Ann.mp3',
        sizeInBytes: 2591921,
        title: 'Barbara Ann',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 10,
        durationInMilliseconds: 138684,
      ),
      AudioFile(
        id: 1000027169,
        path: "/storage/emulated/0/Music/The Beach Boys - California Girls/11 - The Beach Boys - Darlin'.mp3",
        sizeInBytes: 2084199,
        title: "Darlin'",
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 11,
        durationInMilliseconds: 131004,
      ),
      AudioFile(
        id: 1000027170,
        path: "/storage/emulated/0/Music/The Beach Boys - California Girls/12 - The Beach Boys - You're So Good To Me.mp3",
        sizeInBytes: 2673581,
        title: "You're So Good To Me",
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 12,
        durationInMilliseconds: 135158,
      ),
      AudioFile(
        id: 1000027171,
        path: "/storage/emulated/0/Music/The Beach Boys - California Girls/13 - The Beach Boys - Surfin'.mp3",
        sizeInBytes: 4316645,
        title: "Surfin'",
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 13,
        durationInMilliseconds: 202815,
      ),
      AudioFile(
        id: 1000027172,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/14 - The Beach Boys - Girls On the Beach.mp3',
        sizeInBytes: 2771946,
        title: 'Girls On the Beach',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 14,
        durationInMilliseconds: 145763,
      ),
      AudioFile(
        id: 1000027173,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/15 - The Beach Boys - God Only Knows.mp3',
        sizeInBytes: 2389137,
        title: 'God Only Knows',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 15,
        durationInMilliseconds: 170371,
      ),
      AudioFile(
        id: 1000027174,
        path: '/storage/emulated/0/Music/The Beach Boys - California Girls/16 - The Beach Boys - Kokomo.mp3',
        sizeInBytes: 4301247,
        title: 'Kokomo',
        artist: 'The Beach Boys',
        album: 'California Girls',
        trackNumber: 16,
        durationInMilliseconds: 215327,
      ),
    ]);
    final release = await musicBrainz.searchRelease(album);
    expect(release?.mbid, equals('73793cc8-9b19-445f-8c6b-1e52fbe6913f'));
  });

  test('$MusicBrainz.searchArtist ignores duplicate primary keys', () async {
    await db.musicBrainzArtists.insertOne(
      MusicBrainzArtist(mbid: 'd3b2bec4-b70e-460e-b433-a865ceac2de8', name: 'Anastacia', type: 'Person').toCompanion(true),
    );
    musicBrainz = MusicBrainz(RecordPlaybackHttpClient());
    final kuenstlerSongs = KuenstlerSongs('Anastacia', [
      AudioFile(
        id: 18250,
        path: '/storage/0000-0000/Musik/Anastacia - Pieces of a Dream/d1t01. Anastacia - I’m Outta Love.mp3',
        sizeInBytes: 4656721,
        title: 'I’m Outta Love',
        artist: 'Anastacia',
        album: 'Pieces of a Dream',
        trackNumber: 0,
        durationInMilliseconds: 245446,
      ),
      AudioFile(
        id: 18251,
        path: '/storage/0000-0000/Musik/Anastacia - Pieces of a Dream/d1t02. Anastacia - Not That Kind.mp3',
        sizeInBytes: 3727492,
        title: 'Not That Kind',
        artist: 'Anastacia',
        album: 'Pieces of a Dream',
        trackNumber: 0,
        durationInMilliseconds: 203519,
      ),
      AudioFile(
        id: 18252,
        path: '/storage/0000-0000/Musik/Anastacia - Pieces of a Dream/d1t03. Anastacia - Cowboys & Kisses.mp3',
        sizeInBytes: 5099883,
        title: 'Cowboys & Kisses',
        artist: 'Anastacia',
        album: 'Pieces of a Dream',
        trackNumber: 0,
        durationInMilliseconds: 278778,
      ),
    ]);
    final artist = await musicBrainz.searchArtist(kuenstlerSongs.kuenstler, kuenstlerSongs);
    expect(artist?.mbid, equals('d3b2bec4-b70e-460e-b433-a865ceac2de8'));
  });

  test('$MusicBrainz.searchArtist uses cached negative search result without HTTP call', () async {
    await db.artistSearchResults.insertOne(ArtistSearchResult(name: 'Unknown Artist', mbid: null).toCompanion(true));
    musicBrainz = MusicBrainz(_ThrowingHttpClient());
    final artist = await musicBrainz.searchArtist('Unknown Artist', const []);
    expect(artist, isNull);
  });

  test('$MusicBrainz.searchArtist uses type of matched artist when disambiguating multiple matches', () async {
    musicBrainz = MusicBrainz(
      _FakeHttpClient((request) {
        if (request.url.path.endsWith('/artist')) {
          return http.Response(
            jsonEncode({
              'artists': [
                {'id': 'mbid-1', 'name': 'Example', 'score': 100, 'type': 'Group'},
                {'id': 'mbid-2', 'name': 'Example', 'score': 100, 'type': 'Person'},
              ],
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/work')) {
          final artistId = request.url.queryParameters['artist'];
          final works = artistId == 'mbid-2'
              ? [
                  {'title': 'My Song'},
                ]
              : <Map<String, dynamic>>[];
          return http.Response(jsonEncode({'works': works}), 200);
        }
        throw StateError('Unexpected HTTP request: ${request.url}');
      }),
    );
    final songs = [
      AudioFile(
        id: 1,
        path: '/storage/0000-0000/Musik/Example - Album/01 - My Song.mp3',
        sizeInBytes: 1000,
        title: 'My Song',
        artist: 'Example',
        album: 'Album',
        trackNumber: 1,
        durationInMilliseconds: 180000,
      ),
    ];
    final artist = await musicBrainz.searchArtist('Example', songs);
    expect(artist?.mbid, equals('mbid-2'));
    expect(artist?.type, equals('Person'));
  });
}

class _ThrowingHttpClient extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    throw StateError('Unexpected HTTP request: ${request.url}');
  }
}

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this._handler);

  final http.Response Function(http.BaseRequest request) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = _handler(request);
    return http.StreamedResponse(Stream.value(response.bodyBytes), response.statusCode, headers: response.headers);
  }
}
