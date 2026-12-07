import 'package:file/memory.dart';
import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

import 'root_expectations.dart';

/// The templates that every root under test can load.
const Map<String, String> _templates = {
  'exact': 'Exact',
  'exact.liquid': 'Liquid',
  'page.html': 'HTML',
  'page.liquid': 'Liquid',
  'page.md.liquid': 'Markdown',
  '.hidden.liquid': 'Hidden',
  'partials/.hidden.liquid': 'Hidden partial',
  '.liquid': 'Extension only',
  'partials/.liquid': 'Extension only partial',
  '..liquid': 'Dot then extension',
  '...liquid': 'Dot dot then extension',
};

void main() {
  final fileSystem = MemoryFileSystem();
  final directory = fileSystem.directory('/templates');
  for (final MapEntry(key: path, value: content) in _templates.entries) {
    directory.childFile(path)
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
  }

  final createRoots = <String, Root Function({List<String>? extensions})>{
    'MapRoot': ({extensions}) =>
        MapRoot(_templates, extensions: extensions, throwOnMissing: true),
    'FileSystemRoot': ({extensions}) => FileSystemRoot(
      '/templates',
      fileSystem: fileSystem,
      extensions: extensions,
      throwOnMissing: true,
    ),
    'FileSystemRoot.fromDirectory': ({extensions}) =>
        FileSystemRoot.fromDirectory(
          directory,
          extensions: extensions,
          throwOnMissing: true,
        ),
  };

  for (final MapEntry(key: name, value: createRoot) in createRoots.entries) {
    group(name, () {
      test('tries .liquid then .html by default', () async {
        await expectContent(createRoot(), 'page', 'Liquid');
      });

      test('tries the given extensions in order', () async {
        final root = createRoot(extensions: ['.html', '.liquid']);
        await expectContent(root, 'page', 'HTML');
      });

      test('loads a template at the exact path before adding one', () async {
        await expectContent(createRoot(), 'exact', 'Exact');
      });

      test('adds no extension when given none', () async {
        final root = createRoot(extensions: []);
        await expectContent(root, 'exact', 'Exact');
        await expectNotFound(root, 'page');
      });

      test('adds no extension to a path that already has one', () async {
        final root = createRoot();
        await expectContent(root, 'page.html', 'HTML');
        await expectNotFound(root, 'page.md');
      });

      test('does not treat a leading dot as an extension', () async {
        final root = createRoot();
        await expectContent(root, '.hidden', 'Hidden');
        await expectContent(root, 'partials/.hidden', 'Hidden partial');
      });

      test('treats a path that can only name a directory as missing', () async {
        final root = createRoot();
        for (final path in [
          '',
          '.',
          '..',
          'partials/',
          'partials/.',
          'partials/..',
          'exact/',
        ]) {
          await expectNotFound(root, path);
        }
      });

      test('rejects an extension without a leading dot', () {
        for (final extension in ['liquid', '.', '']) {
          expect(
            () => createRoot(extensions: ['.html', extension]),
            throwsArgumentError,
          );
        }
      });

      test('copies the extensions, so later changes have no effect', () async {
        final extensions = ['.html'];
        final root = createRoot(extensions: extensions);

        extensions[0] = '.liquid';

        await expectContent(root, 'page', 'HTML');
      });
    });
  }
}
