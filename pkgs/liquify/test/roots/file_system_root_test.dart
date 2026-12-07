import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

import 'root_expectations.dart';

void main() {
  late MemoryFileSystem fileSystem;
  late Directory templates;
  late File header;

  setUp(() {
    fileSystem = MemoryFileSystem();
    templates = fileSystem.directory('/templates')..createSync();
    templates.childFile('page.liquid').writeAsStringSync('Page');
    header = templates.childDirectory('partials').childFile('header.liquid')
      ..createSync(recursive: true)
      ..writeAsStringSync('Header');
    fileSystem.directory('/elsewhere').createSync();
    fileSystem.file('/secret.liquid').writeAsStringSync('Secret');
    fileSystem.file('/templates-private/secret.liquid')
      ..createSync(recursive: true)
      ..writeAsStringSync('Secret');
  });

  group('FileSystemRoot()', () {
    test('resolves templates relative to the base path', () async {
      final root = FileSystemRoot('/templates', fileSystem: fileSystem);

      expect(root.fileSystem, same(fileSystem));
      for (final source in await resolveBoth(root, 'partials/header')) {
        expect(source.uri, header.uri);
        expect(source.content, 'Header');
      }
    });

    test('normalizes the base path', () {
      final root = FileSystemRoot(
        '/other/../templates/',
        fileSystem: fileSystem,
      );
      expect(root.baseDirectory.path, '/templates');
    });

    test('resolves a relative base path when the root is created', () async {
      fileSystem.currentDirectory = '/';
      final root = FileSystemRoot('templates', fileSystem: fileSystem);

      fileSystem.currentDirectory = '/elsewhere';

      expect(root.baseDirectory.path, '/templates');
      for (final source in await resolveBoth(root, 'partials/header')) {
        expect(source.uri, header.uri);
        expect(source.content, 'Header');
      }
    });

    test('requires a file system on platforms without dart:io', () {
      expect(() => FileSystemRoot('/templates'), throwsStateError);
    }, testOn: '!vm');
  });

  group('FileSystemRoot.fromDirectory()', () {
    test('resolves templates relative to the directory', () async {
      final root = FileSystemRoot.fromDirectory(templates);

      expect(root.baseDirectory, same(templates));
      expect(root.fileSystem, same(fileSystem));
      for (final source in await resolveBoth(root, 'partials/header')) {
        expect(source.uri, header.uri);
        expect(source.content, 'Header');
      }
    });

    test('normalizes the directory', () {
      final root = FileSystemRoot.fromDirectory(
        fileSystem.directory('/other/../templates/'),
      );
      expect(root.baseDirectory.path, '/templates');
    });

    test('resolves a relative directory when the root is created', () async {
      fileSystem.currentDirectory = '/';
      final root = FileSystemRoot.fromDirectory(
        fileSystem.directory('templates'),
      );

      fileSystem.currentDirectory = '/elsewhere';

      expect(root.baseDirectory.path, '/templates');
      for (final source in await resolveBoth(root, 'partials/header')) {
        expect(source.uri, header.uri);
        expect(source.content, 'Header');
      }
    });
  });

  test('resolves a path that climbs back into the base directory', () async {
    final root = FileSystemRoot('/templates', fileSystem: fileSystem);
    await expectContent(root, 'partials/../page', 'Page');
  });

  test(
    'treats an absolute path as missing, even inside the base directory',
    () async {
      final root = FileSystemRoot(
        '/templates',
        fileSystem: fileSystem,
        throwOnMissing: true,
      );
      for (final path in [
        '/templates/page',
        '/templates/page.liquid',
        '/templates/partials/header',
      ]) {
        await expectNotFound(root, path);
      }
    },
  );

  group('treats a path outside the base directory as missing', () {
    const outsidePaths = [
      '/secret',
      '/secret.liquid',
      '../secret',
      'partials/../../secret',
      '../templates-private/secret',
    ];

    for (final basePath in [
      '/templates',
      '/templates/',
      '/other/../templates',
      'templates',
    ]) {
      test('from base directory $basePath', () async {
        fileSystem.currentDirectory = '/';
        final root = FileSystemRoot.fromDirectory(
          fileSystem.directory(basePath),
          throwOnMissing: true,
        );

        await expectContent(root, 'page', 'Page');
        for (final path in outsidePaths) {
          await expectNotFound(root, path);
        }
      });
    }
  });

  group('a missing template', () {
    test('resolves to an empty source by default', () async {
      final root = FileSystemRoot('/templates', fileSystem: fileSystem);
      await expectEmpty(root, 'missing');
    });

    test('throws if throwOnMissing is true', () async {
      final root = FileSystemRoot(
        '/templates',
        fileSystem: fileSystem,
        throwOnMissing: true,
      );
      // A directory isn't a template, even at the exact path.
      for (final path in ['missing', 'missing.liquid', 'partials']) {
        await expectNotFound(root, path);
      }
    });
  });

  group('with Windows paths', () {
    late MemoryFileSystem windows;

    setUp(() {
      windows = MemoryFileSystem(style: FileSystemStyle.windows);
      windows.file(r'C:\templates\partials\header.liquid')
        ..createSync(recursive: true)
        ..writeAsStringSync('Header');
      windows.file(r'C:\templates\partials\.liquid').writeAsStringSync('Dot');
      windows.file(r'C:\secret.liquid').writeAsStringSync('Secret');
      windows.file(r'D:\secret.liquid')
        ..createSync(recursive: true)
        ..writeAsStringSync('Secret');
    });

    test('resolves a path with either separator', () async {
      final root = FileSystemRoot(r'C:\templates', fileSystem: windows);
      await expectContent(root, 'partials/header', 'Header');
      await expectContent(root, r'partials\header', 'Header');
    });

    test('adds the current drive to a base directory without one', () async {
      windows.currentDirectory = r'C:\';
      for (final root in [
        FileSystemRoot(r'\templates', fileSystem: windows),
        FileSystemRoot.fromDirectory(windows.directory(r'\templates')),
      ]) {
        expect(root.baseDirectory.path, r'C:\templates');
        await expectContent(root, 'partials/header', 'Header');
      }
    });

    test(
      'treats an absolute path as missing, even inside the base directory',
      () async {
        final root = FileSystemRoot(
          r'C:\templates',
          fileSystem: windows,
          throwOnMissing: true,
        );
        for (final path in [
          r'C:\templates\partials\header',
          'C:/templates/partials/header',
          r'\templates\partials\header',
          '/templates/partials/header',
        ]) {
          await expectNotFound(root, path);
        }
      },
    );

    test('treats a path ending in either separator as missing', () async {
      final root = FileSystemRoot(
        r'C:\templates',
        fileSystem: windows,
        throwOnMissing: true,
      );
      await expectNotFound(root, 'partials/');
      await expectNotFound(root, r'partials\');
    });

    test('treats a path outside the base directory as missing', () async {
      final root = FileSystemRoot(
        r'C:\templates',
        fileSystem: windows,
        throwOnMissing: true,
      );
      for (final path in [
        '../secret',
        r'..\secret',
        r'partials\..\..\secret',
        r'C:\secret',
        r'D:\secret',
        '/secret',
        r'\secret',
      ]) {
        await expectNotFound(root, path);
      }
    });
  });
}
