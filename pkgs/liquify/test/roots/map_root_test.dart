import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

import 'root_expectations.dart';

void main() {
  test('resolves a template by its path, without a location', () async {
    final root = MapRoot({'partials/header.liquid': 'Header'});

    for (final source in await resolveBoth(root, 'partials/header.liquid')) {
      expect(source.uri, isNull);
      expect(source.content, 'Header');
    }
  });

  test('sees templates added to the map after it is created', () async {
    final templates = <String, String>{};
    final root = MapRoot(templates);

    templates['page.liquid'] = 'Page';

    await expectContent(root, 'page', 'Page');
  });

  test('ignores a key that can only name a directory', () async {
    final root = MapRoot({
      '': 'Empty',
      '.': 'Dot',
      '..': 'Dot dot',
      'partials/': 'Partials',
    }, throwOnMissing: true);
    for (final path in ['', '.', '..', 'partials/']) {
      await expectNotFound(root, path);
    }
  });

  group('a missing template', () {
    test('resolves to an empty source by default', () async {
      await expectEmpty(MapRoot({'page.liquid': 'Page'}), 'missing');
    });

    test('throws if throwOnMissing is true', () async {
      final root = MapRoot({'page.liquid': 'Page'}, throwOnMissing: true);
      for (final path in ['missing', 'missing.liquid', '']) {
        await expectNotFound(root, path);
      }
    });
  });
}
