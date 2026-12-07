/// @docImport '../template.dart';
/// @docImport 'file_system_root.dart';
/// @docImport 'map_root.dart';
library;

/// Thrown when a [Root] can't find a requested template.
class TemplateNotFoundException implements Exception {
  /// The path of the template that couldn't be found.
  final String path;

  /// Creates an exception for the missing template at [path].
  const TemplateNotFoundException(this.path);

  @override
  String toString() => 'TemplateNotFoundException: $path';
}

/// A template loaded by a [Root].
final class Source {
  /// Where the template was loaded from, if anywhere.
  ///
  /// For example, a [FileSystemRoot] sets this to the URI of the file,
  /// while a [MapRoot] leaves it `null`.
  final Uri? uri;

  /// The unparsed text of the template.
  final String content;

  /// Creates a source with [content], loaded from [uri].
  const Source(this.uri, this.content);

  /// Creates a source with no [uri] and empty [content],
  /// such as for a missing template.
  const Source.empty() : uri = null, content = '';
}

/// A source of templates, such as a directory or an in-memory map.
///
/// [Template.fromFile] loads templates by path from a root,
/// as do tags such as `render`, `include`, and `layout`.
///
/// To load templates from somewhere a [MapRoot] or [FileSystemRoot] can't,
/// extend this class and override [resolve].
/// Override [resolveAsync] too, to load templates without blocking.
abstract class Root {
  /// Allows subclasses to have `const` constructors.
  const Root();

  /// Returns the template at [path], relative to this root,
  /// such as `header` or `partials/header.liquid`.
  ///
  /// If no template matches, throws a [TemplateNotFoundException]
  /// or returns a [Source.empty], depending on the root.
  Source resolve(String path);

  /// Asynchronously returns the template at [path], like [resolve].
  ///
  /// The default implementation calls [resolve].
  /// Override this to load templates without blocking.
  Future<Source> resolveAsync(String path) async => resolve(path);
}
