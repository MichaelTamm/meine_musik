import 'package:flutter_test/flutter_test.dart';
import 'package:meine_musik/utils.dart';

void main() {
  test('expandIndexed', () {
    expect([1, 2].expandIndexed((i, index) => ['$i@$index']), ['1@0', '2@1']);
  });

  group('formatAppVersion', () {
    test('returns version as-is when it ends with -dev', () {
      expect(formatAppVersion('2.0.0-dev', 123, commitCount: ''), '2.0.0-dev');
      expect(formatAppVersion('2.0.0-dev', 123, commitCount: '125'), '2.0.0-dev');
    });

    test('uses commitCount when non-empty and not -dev', () {
      expect(formatAppVersion('2.0.0', 123, commitCount: '125'), '2.0.0+125');
    });

    test('uses buildNumber when commitCount is empty and not -dev', () {
      expect(formatAppVersion('2.0.0', 123, commitCount: ''), '2.0.0+123');
    });
  });
}
