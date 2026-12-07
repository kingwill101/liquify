/// @docImport 'file_system_root.dart';
library;

import 'package:file/file.dart';

/// Throws a [StateError], because platforms without `dart:io`
/// have no file system for [FileSystemRoot] to read from by default.
FileSystem defaultFileSystem() => throw StateError(
  'FileSystemRoot has no default file system on platforms without dart:io. '
  'Pass a fileSystem, such as a MemoryFileSystem from '
  'package:file/memory.dart, or use FileSystemRoot.fromDirectory '
  'with a directory from one.',
);
