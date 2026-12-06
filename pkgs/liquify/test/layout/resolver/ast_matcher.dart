import 'package:liquify/parser.dart';
import 'package:test/test.dart';

/// A utility class for building matchers to validate AST structures
class ASTMatcher {
  /// Matches a TextNode with the given text
  static Matcher text(String text) {
    return isA<TextNode>().having((t) => t.text, 'text', contains(text));
  }

  /// Validates that the AST contains nodes matching all the given matchers
  static void validateAST(List<ASTNode> ast, List<Matcher> matchers) {
    for (var matcher in matchers) {
      expect(
        ast,
        contains(matcher),
        reason: 'AST should contain node matching: $matcher',
      );
    }
  }
}
