import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

import 'root_expectations.dart';

/// A custom root that only overrides [resolve],
/// the minimum that a custom root needs.
class _SyncOnlyRoot extends Root {
  final Map<String, String> _templates;

  const _SyncOnlyRoot(this._templates);

  @override
  Source resolve(String path) => switch (_templates[path]) {
    final content? => Source(Uri.parse('test:$path'), content),
    null => throw TemplateNotFoundException(path),
  };
}

/// A custom root that records which of its methods loaded each template.
class _RecordingRoot extends _SyncOnlyRoot {
  final List<String> syncLoads = [];
  final List<String> asyncLoads = [];

  _RecordingRoot(super.templates);

  @override
  Source resolve(String path) {
    syncLoads.add(path);
    return super.resolve(path);
  }

  @override
  Future<Source> resolveAsync(String path) async {
    asyncLoads.add(path);
    return super.resolve(path);
  }
}

void main() {
  test('resolveAsync returns the result of resolve by default', () async {
    const root = _SyncOnlyRoot({'page': 'Page'});

    final source = await root.resolveAsync('page');
    expect(source.uri, Uri.parse('test:page'));
    expect(source.content, 'Page');
    await expectNotFound(root, 'missing');
  });

  for (final tag in ['render', 'include']) {
    group('the $tag tag', () {
      test('loads partials from a custom root', () async {
        const root = _SyncOnlyRoot({'partial': 'Partial'});
        final source = '{% $tag "partial" %}';

        expect(Template.parse(source, root: root).render(), 'Partial');
        expect(
          await Template.parse(source, root: root).renderAsync(),
          'Partial',
        );
      });

      test('loads with resolve when rendering synchronously', () {
        final root = _RecordingRoot({'partial': 'Partial'});

        Template.parse('{% $tag "partial" %}', root: root).render();

        expect(root.syncLoads, ['partial']);
        expect(root.asyncLoads, isEmpty);
      });

      test('loads with resolveAsync when rendering asynchronously', () async {
        final root = _RecordingRoot({'partial': 'Partial'});

        await Template.parse('{% $tag "partial" %}', root: root).renderAsync();

        expect(root.syncLoads, isEmpty);
        expect(root.asyncLoads, ['partial']);
      });

      test('propagates a TemplateNotFoundException from the root', () async {
        const root = _SyncOnlyRoot({});
        final template = Template.parse('{% $tag "missing" %}', root: root);
        final throwsNotFound = throwsA(isA<TemplateNotFoundException>());

        expect(() => template.render(), throwsNotFound);
        await expectLater(template.renderAsync(), throwsNotFound);
      });
    });
  }

  group('Liquid', () {
    test('loads partials from its root in templates it parses', () async {
      final liquid = Liquid(root: const _SyncOnlyRoot({'partial': 'Partial'}));
      final template = liquid.parse('[{% render "partial" %}]');
      const include = '[{% include "partial" %}]';

      expect(template.render(), '[Partial]');
      expect(await template.renderAsync(), '[Partial]');
      expect(liquid.renderString(include), '[Partial]');
      expect(await liquid.renderStringAsync(include), '[Partial]');
    });

    test('loads a file and its partials from its root', () {
      final liquid = Liquid(
        root: const _SyncOnlyRoot({
          'page': '[{% render "partial" %}]',
          'partial': 'Partial',
        }),
      );
      expect(liquid.parseFile('page').render(), '[Partial]');
    });

    test('prefers a root passed to parseFile over its own', () {
      final liquid = Liquid(
        root: const _SyncOnlyRoot({'page': 'Page', 'partial': 'Partial'}),
      );
      const fileRoot = _SyncOnlyRoot({
        'page': '[{% render "partial" %}]',
        'partial': 'File partial',
      });
      expect(liquid.parseFile('page', fileRoot).render(), '[File partial]');
    });
  });
}
