import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:meine_musik/services/CoverArtArchive.dart';
import 'package:meine_musik/utils.dart';

import '../RecordPlaybackHttpClient.dart';

void main() {
  test('$CoverArtArchive.getAlbumCoverThumbnail falls back to release-group when release has no cover art (Glashaus)', () async {
    final coverArtArchive = CoverArtArchive(RecordPlaybackHttpClient());
    final thumbnail = await coverArtArchive.getAlbumCoverThumbnail(
      'a79a5a69-5bca-45f9-a29b-32ff3939fcc2',
      releaseGroupMbid: 'fe62a837-c347-3fbc-9f28-7d1d6eea12cf',
    );
    expect(thumbnail, isNotNull);
    expect(determineFilenameExtension(thumbnail!), equals('jpg'));
  });

  test('$CoverArtArchive.getAlbumCoverThumbnail skips release-group fallback when releaseGroupMbid is TODO', () async {
    final requestedUris = <Uri>[];
    final coverArtArchive = CoverArtArchive(_NotFoundHttpClient(requestedUris));
    final thumbnail = await coverArtArchive.getAlbumCoverThumbnail('missing-release', releaseGroupMbid: 'TODO');
    expect(thumbnail, isNull);
    expect(requestedUris, equals([Uri.https('coverartarchive.org', '/release/missing-release')]));
  });
}

class _NotFoundHttpClient extends http.BaseClient {
  _NotFoundHttpClient(this._requestedUris);

  final List<Uri> _requestedUris;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    _requestedUris.add(request.url);
    return http.StreamedResponse(Stream.empty(), 404);
  }
}
