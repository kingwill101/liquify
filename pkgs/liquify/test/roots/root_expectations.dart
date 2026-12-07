import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

/// Returns the sources that [Root.resolve] and [Root.resolveAsync]
/// load from [root] for [path], in that order.
Future<List<Source>> resolveBoth(Root root, String path) async => [
  root.resolve(path),
  await root.resolveAsync(path),
];

/// Expects both [Root.resolve] and [Root.resolveAsync]
/// to load [content] from [root] for [path].
Future<void> expectContent(Root root, String path, String content) async {
  for (final source in await resolveBoth(root, path)) {
    expect(source.content, content);
  }
}

/// Expects both [Root.resolve] and [Root.resolveAsync]
/// to return a [Source.empty] from [root] for [path].
Future<void> expectEmpty(Root root, String path) async {
  for (final source in await resolveBoth(root, path)) {
    expect(source.uri, isNull);
    expect(source.content, isEmpty);
  }
}

/// Expects both [Root.resolve] and [Root.resolveAsync] to throw
/// a [TemplateNotFoundException] from [root] for [path].
Future<void> expectNotFound(Root root, String path) async {
  final throwsNotFound = throwsA(
    isA<TemplateNotFoundException>().having((e) => e.path, 'path', path),
  );
  expect(() => root.resolve(path), throwsNotFound);
  await expectLater(root.resolveAsync(path), throwsNotFound);
}
