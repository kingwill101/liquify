@TestOn('vm')
library;

import 'dart:io';

import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

import 'root_expectations.dart';

void main() {
  late Directory templates;

  setUp(() {
    templates = Directory.systemTemp.createTempSync('liquify_test_');
    File.fromUri(
      templates.uri.resolve('page.liquid'),
    ).writeAsStringSync('Page');
  });

  tearDown(() => templates.deleteSync(recursive: true));

  test('reads from the local file system by default', () async {
    final root = FileSystemRoot(templates.path);

    for (final source in await resolveBoth(root, 'page')) {
      expect(source.uri, templates.uri.resolve('page.liquid'));
      expect(source.content, 'Page');
    }
  });
}
