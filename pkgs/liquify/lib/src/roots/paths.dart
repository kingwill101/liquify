import 'dart:math' show max;

/// Whether [path] could name a file, rather than only a directory.
///
/// A path can only name a directory if
/// it's empty, ends in a separator, or its last segment is `.` or `..`.
/// Segments are separated by `/`, and also by [separator],
/// such as `\` on Windows.
bool namesFile(String path, {String separator = '/'}) {
  final start = max(path.lastIndexOf('/'), path.lastIndexOf(separator)) + 1;
  final name = path.substring(start);
  return name.isNotEmpty && name != '.' && name != '..';
}
