/// The extensions that roots try appending, in order,
/// to a path without one, unless given others.
const List<String> defaultExtensions = ['.liquid', '.html'];

/// Returns an unmodifiable copy of [extensions],
/// or [defaultExtensions] if [extensions] is `null`.
///
/// Throws an [ArgumentError] if an extension isn't a
/// `.` followed by at least one character.
List<String> extensionsOrDefault(List<String>? extensions) {
  if (extensions == null) return defaultExtensions;
  for (final extension in extensions) {
    if (extension.length < 2 || !extension.startsWith('.')) {
      throw ArgumentError.value(
        extension,
        'extensions',
        'Must start with a "." followed by at least one character, '
            'such as ".liquid"',
      );
    }
  }
  return List.unmodifiable(extensions);
}
