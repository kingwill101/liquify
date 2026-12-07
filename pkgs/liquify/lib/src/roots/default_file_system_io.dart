/// @docImport 'file_system_root.dart';
library;

import 'package:file/file.dart';
import 'package:file/local.dart';

/// Returns the [LocalFileSystem],
/// which [FileSystemRoot] reads from when given no other file system.
FileSystem defaultFileSystem() => const LocalFileSystem();
