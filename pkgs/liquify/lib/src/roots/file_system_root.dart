import 'package:file/file.dart';

import 'default_file_system_stub.dart'
    if (dart.library.io) 'default_file_system_io.dart';
import 'extensions.dart';
import 'paths.dart';
import 'root.dart';

/// A [Root] that loads templates from files in a base directory.
///
/// A path matches the file at that path, relative to [baseDirectory].
/// If there's none and the path has no extension, such as `header`,
/// it matches the first file at the path with an extension appended,
/// such as `header.liquid`.
/// An absolute path, a path that can only name a directory,
/// and a path that resolves outside of [baseDirectory] match nothing.
/// These checks only compare paths, so a symbolic link inside
/// [baseDirectory] is followed, even if it points outside of it.
///
/// Reads from the local file system unless given another [FileSystem],
/// which is required on platforms without `dart:io`, such as the web.
///
/// ```dart
/// final root = FileSystemRoot('templates');
///
/// // Loads the first of `templates/page`, `templates/page.liquid`,
/// // and `templates/page.html` that exists.
/// final template = Template.fromFile('page', root);
/// ```
final class FileSystemRoot extends Root {
  /// The absolute, normalized directory that
  /// template paths are relative to.
  final Directory baseDirectory;

  /// The extensions to try appending, in order, to a path without one.
  final List<String> _extensions;

  /// Whether a missing template throws a [TemplateNotFoundException],
  /// instead of resolving to a [Source.empty].
  final bool throwOnMissing;

  /// Creates a root that loads templates from [basePath] in [fileSystem],
  /// or in the local file system if [fileSystem] is omitted.
  ///
  /// A relative [basePath] is resolved against the working directory
  /// of the file system when the root is created,
  /// as is a Windows path without a drive, such as `\templates`.
  /// If [extensions] is omitted, `.liquid` then `.html` are tried.
  ///
  /// Throws an [ArgumentError] if an extension isn't a
  /// `.` followed by at least one character.
  /// Throws a [StateError] if [fileSystem] is
  /// omitted on a platform without `dart:io`.
  FileSystemRoot(
    String basePath, {
    FileSystem? fileSystem,
    List<String>? extensions,
    bool throwOnMissing = false,
  }) : this.fromDirectory(
         (fileSystem ?? defaultFileSystem()).directory(basePath),
         extensions: extensions,
         throwOnMissing: throwOnMissing,
       );

  /// Creates a root that loads templates from [directory],
  /// in the file system that it belongs to.
  ///
  /// A relative [directory] is resolved against the working directory
  /// of its file system when the root is created,
  /// as is a Windows path without a drive, such as `\templates`.
  /// If [extensions] is omitted, `.liquid` then `.html` are tried.
  ///
  /// Throws an [ArgumentError] if an extension isn't a
  /// `.` followed by at least one character.
  FileSystemRoot.fromDirectory(
    Directory directory, {
    List<String>? extensions,
    this.throwOnMissing = false,
  }) : baseDirectory = _absoluteDirectory(directory),
       _extensions = extensionsOrDefault(extensions);

  /// The file system of [baseDirectory], which templates are loaded from.
  FileSystem get fileSystem => baseDirectory.fileSystem;

  /// Returns [directory] at its absolute, normalized path,
  /// or [directory] itself if its path is already in that form.
  ///
  /// A relative path is resolved against the
  /// working directory of the file system.
  /// Doesn't check [Directory.isAbsolute], which on some file systems
  /// is `true` for a Windows path without a drive, such as `\templates`.
  static Directory _absoluteDirectory(Directory directory) {
    final fileSystem = directory.fileSystem;
    final p = fileSystem.path;
    final path = p.normalize(p.absolute(directory.path));
    return path == directory.path ? directory : fileSystem.directory(path);
  }

  /// The files that [path] could match, in the order to try them.
  ///
  /// None if [path] is absolute or can only name a directory.
  /// Excludes files outside of [baseDirectory],
  /// such as from a path that climbs out with `..`.
  Iterable<File> _candidates(String path) sync* {
    final p = fileSystem.path;
    if (p.isAbsolute(path) || !namesFile(path, separator: p.separator)) {
      return;
    }
    final basePath = baseDirectory.path;
    final suffixes = ['', if (p.extension(path).isEmpty) ..._extensions];
    for (final suffix in suffixes) {
      final candidate = p.normalize(p.join(basePath, '$path$suffix'));
      if (p.isWithin(basePath, candidate)) {
        yield fileSystem.file(candidate);
      }
    }
  }

  @override
  Source resolve(String path) {
    for (final file in _candidates(path)) {
      if (file.existsSync()) {
        return Source(file.uri, file.readAsStringSync());
      }
    }
    return _missing(path);
  }

  /// Asynchronously returns the template at [path], like [resolve],
  /// without blocking while reading files.
  @override
  Future<Source> resolveAsync(String path) async {
    for (final file in _candidates(path)) {
      if (await file.exists()) {
        return Source(file.uri, await file.readAsString());
      }
    }
    return _missing(path);
  }

  /// Throws a [TemplateNotFoundException] for [path] if [throwOnMissing],
  /// otherwise returns a [Source.empty].
  Source _missing(String path) {
    if (throwOnMissing) throw TemplateNotFoundException(path);
    return const Source.empty();
  }
}
