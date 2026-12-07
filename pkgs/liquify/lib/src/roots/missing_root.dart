/// @docImport 'root.dart';
library;

/// Returns the [StateError] to throw when
/// the template at [path] must be loaded, but no [Root] is set.
StateError missingRootError(String path) => StateError(
  'Can\'t load "$path" because no Root is set. '
  'Pass a root to Template.parse or the Liquid constructor, '
  'or set one with Environment.setRoot.',
);
