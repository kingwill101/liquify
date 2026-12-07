import 'package:liquify/liquify.dart';

/// A root of in-memory templates that tests can add to with [addFile].
class TestRoot extends Root {
  final Map<String, String> files = {};

  @override
  Source resolve(String path) {
    final content = files[path];
    if (content == null) throw TemplateNotFoundException(path);
    return Source(Uri.parse(path), content);
  }

  void addFile(String path, String content) {
    files[path] = content;
  }
}
