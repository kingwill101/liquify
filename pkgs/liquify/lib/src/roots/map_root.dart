import 'extensions.dart';
import 'paths.dart';
import 'root.dart';

/// A [Root] that loads templates from a map of paths to content.
///
/// A path matches the template with that key.
/// If there's none and the path has no extension, such as `header`,
/// it matches the first template whose key is the path with
/// an extension appended, such as `header.liquid`.
/// A path that can only name a directory, such as an empty path
/// or one that ends in `/`, matches nothing.
///
/// Useful for tests, examples, and templates bundled into code.
///
/// ```dart
/// final root = MapRoot({'header.liquid': 'Hello, {{ name }}!'});
///
/// // Loads `header.liquid`.
/// final template = Template.fromFile('header', root);
/// ```
final class MapRoot extends Root {
  /// The content of each template, keyed by path.
  final Map<String, String> _templates;

  /// Whether a missing template throws a [TemplateNotFoundException],
  /// instead of resolving to a [Source.empty].
  final bool throwOnMissing;

  /// The extensions to try appending, in order, to a path without one.
  final List<String> _extensions;

  /// Creates a root that loads templates from [templates].
  ///
  /// The map isn't copied, so later changes to it affect the root.
  /// If [extensions] is omitted, `.liquid` then `.html` are tried.
  ///
  /// Throws an [ArgumentError] if an extension isn't a
  /// `.` followed by at least one character.
  MapRoot(
    Map<String, String> templates, {
    this.throwOnMissing = false,
    List<String>? extensions,
  }) : _templates = templates,
       _extensions = extensionsOrDefault(extensions);

  /// The keys that [path] could match, in the order to try them.
  ///
  /// None if [path] can only name a directory.
  Iterable<String> _candidates(String path) sync* {
    if (!namesFile(path)) return;
    yield path;
    if (!_hasExtension(path)) {
      for (final extension in _extensions) {
        yield '$path$extension';
      }
    }
  }

  @override
  Source resolve(String path) {
    for (final key in _candidates(path)) {
      if (_templates[key] case final content?) {
        return Source(null, content);
      }
    }

    if (throwOnMissing) throw TemplateNotFoundException(path);
    return const Source.empty();
  }

  /// Whether the last segment of [path] has an extension.
  ///
  /// As in `package:path`, a leading `.` doesn't start an extension,
  /// so `.header` has none, but `.header.liquid` does.
  static bool _hasExtension(String path) =>
      path.lastIndexOf('.') > path.lastIndexOf('/') + 1;
}
