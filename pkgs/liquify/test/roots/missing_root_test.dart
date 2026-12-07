import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

void main() {
  group('throws a StateError naming the template when no root is set', () {
    final throwsMissingRoot = throwsA(
      isA<StateError>().having(
        (e) => e.message,
        'message',
        contains('"partial"'),
      ),
    );

    for (final tag in ['render', 'include', 'layout']) {
      test('for $tag', () async {
        final template = Template.parse('{% $tag "partial" %}');
        expect(() => template.render(), throwsMissingRoot);
        await expectLater(template.renderAsync(), throwsMissingRoot);
      });
    }

    test('for Liquid.parseFile', () {
      expect(() => Liquid().parseFile('partial'), throwsMissingRoot);
    });
  });
}
