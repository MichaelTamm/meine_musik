import 'package:flutter_test/flutter_test.dart';
import 'package:meine_musik/drift/database.dart';
import 'package:meine_musik/env.dart';
import 'package:meine_musik/model/AudioFile.dart';
import 'package:meine_musik/model/AudioFolder.dart';

import '../testdata.dart';

void main() {
  test('groupAudioFiles', () {
    final audioFiles = [
      '/storage/emulated/0/Samsung/Music/Over the Horizon.mp3',
      '/storage/emulated/0/myrecording.mp3',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio/AUD-20191203-WA0000.mp3',
      '/storage/0000-0000/Voice Recorder/Sprache 001_sd.m4a',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio/AUD-20200302-WA0000.mp3',
      '/storage/0000-0000/Voice Recorder/Sprache 002_sd.m4a',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Audio/AUD-20210219-WA0001.mp3',
      '/storage/emulated/0/WhatsApp/Media/WhatsApp Documents/Spreeradio 105.5 . 2021-05-07 - Interview mit Bernd Hahn',
      '/storage/0000-0000/Musik/Alicia Keys - Songs In A Minor/01 - Alicia Keys - Piano & I.mp3',
      '/storage/0000-0000/Musik/Alicia Keys - Songs In A Minor/02 - Alicia Keys - Girlfriend.mp3',
      '/storage/0000-0000/Musik/Alicia Keys - Songs In A Minor/03 - Alicia Keys - How Come You Don\'t Call Me.mp3',
      '/storage/0000-0000/Musik/Alicia Keys - Songs In A Minor/04 - Alicia Keys - Fallin\'.mp3',
      '/storage/0000-0000/Musik/Alicia Keys - Songs In A Minor/05 - Alicia Keys - Troubles.mp3',
    ].map((path) => anAudioFile(path: path)).toList();
    expect(logic.groupAudioFiles(audioFiles).prettyPrint(), '''
Dieses Gerät
├── Musik
│   └── Alicia Keys - Songs In A Minor
│       ├── 01 - Alicia Keys - Piano & I.mp3
│       ├── 02 - Alicia Keys - Girlfriend.mp3
│       ├── 03 - Alicia Keys - How Come You Don't Call Me.mp3
│       ├── 04 - Alicia Keys - Fallin'.mp3
│       └── 05 - Alicia Keys - Troubles.mp3
├── Samsung
│   └── Music
│       └── Over the Horizon.mp3
├── Voice Recorder
│   ├── Sprache 001_sd.m4a
│   └── Sprache 002_sd.m4a
├── WhatsApp
│   └── Media
│       ├── WhatsApp Audio
│       │   ├── AUD-20191203-WA0000.mp3
│       │   ├── AUD-20200302-WA0000.mp3
│       │   └── AUD-20210219-WA0001.mp3
│       └── WhatsApp Documents
│           └── Spreeradio 105.5 . 2021-05-07 - Interview mit Bernd Hahn
└── myrecording.mp3
''');
  });

  test('splitArtistStringHeuristic', () {
    expect(logic.splitArtistStringHeuristic(''), equals([]));
    expect(logic.splitArtistStringHeuristic('Simon & Garfunkel'), equals(['Simon & Garfunkel']));
    expect(logic.splitArtistStringHeuristic('Simon and Garfunkel'), equals(['Simon and Garfunkel']));
    expect(logic.splitArtistStringHeuristic('Hans Zimmer & Lisa Gerrard'), equals(['Hans Zimmer', 'Lisa Gerrard']));
  });

  group('groupSongsByKuenstler', () {
    test('groups songs with different artist spellings sharing the same MBID under the canonical name', () {
      const mbid = '401c3991-b76b-499d-8082-9f2df958ef78';
      final song1 = anAudioFile(id: 1, artist: 'Phil Collins');
      final song2 = anAudioFile(id: 2, artist: 'Phill Collins');
      final song3 = anAudioFile(id: 3, artist: 'Phil Collins ft. Phill Collins');

      final result = logic.groupSongsByKuenstler(
        [song1, song2, song3],
        searchResults: const [
          ArtistSearchResult(name: 'Phil Collins', mbid: mbid),
          ArtistSearchResult(name: 'Phill Collins', mbid: mbid),
        ],
        artists: const [MusicBrainzArtist(mbid: mbid, name: 'Phil Collins', type: 'Person')],
      );

      expect(result, hasLength(1));
      expect(result.first.kuenstler, 'Phil Collins');
      expect(result.first.kuenstlerMbid, mbid);
      expect(result.first.toList(), [song1, song2, song3]);
    });

    test('groups artists without an MBID by normalized name', () {
      final song1 = anAudioFile(id: 1, artist: 'Phil Collins');
      final song2 = anAudioFile(id: 2, artist: 'phil collins');

      final result = logic.groupSongsByKuenstler([song1, song2]);

      expect(result, hasLength(1));
      expect(result.first.kuenstler, 'Phil Collins');
      expect(result.first.kuenstlerMbid, '');
      expect(result.first.toList(), [song1, song2]);
    });

    test('sorts songs and artists alphabetically using normalized names', () {
      final songZ = anAudioFile(id: 1, artist: 'Zebra', title: 'Zeppelin');
      final songB = anAudioFile(id: 2, artist: 'Zebra', title: 'beta');
      final songAe = anAudioFile(id: 3, artist: 'Zebra', title: 'Äpfel');
      final songSame1 = anAudioFile(id: 5, artist: 'Die Ärzte', title: 'Schrei nach Liebe');
      final songSame2 = anAudioFile(id: 4, artist: 'Die Ärzte', title: 'Schrei nach Liebe');
      final songLower = anAudioFile(id: 6, artist: 'abba', title: 'Waterloo');

      final result = logic.groupSongsByKuenstler([songZ, songB, songAe, songSame1, songSame2, songLower]);

      expect(result.map((it) => it.kuenstler), ['abba', 'Die Ärzte', 'Zebra']);
      expect(result[1].toList(), [songSame2, songSame1]);
      expect(result[2].toList(), [songAe, songB, songZ]);
    });
  });
}

extension on AudioFolder {
  String prettyPrint() {
    final sb = StringBuffer(name)..writeln();
    _prettyPrint(sb, '', null);
    return sb.toString();
  }

  void _prettyPrint(StringBuffer sb, String prefix, bool? isLastFolder) {
    String childPrefix;
    if (isLastFolder == null) {
      childPrefix = '';
    } else {
      sb
        ..write(prefix)
        ..write(isLastFolder ? '└── ' : '├── ')
        ..writeln(name);
      childPrefix = prefix + (isLastFolder ? '    ' : '│   ');
    }
    final children = [...subfolders, ...files];
    for (var i = 0; i < children.length; i++) {
      final isLast = i == children.length - 1;
      if (children[i] is AudioFile) {
        sb.writeln('$childPrefix${isLast ? '└── ' : '├── '}${(children[i] as AudioFile).fileName}');
      } else if (children[i] is AudioFolder) {
        (children[i] as AudioFolder)._prettyPrint(sb, childPrefix, isLast);
      }
    }
  }
}
