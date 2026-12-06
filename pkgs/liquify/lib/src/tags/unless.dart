import 'package:liquify/src/tags/if.dart';

class UnlessTag extends IfTag {
  UnlessTag(super.content, super.filters);

  @override
  bool get negateCondition => true;
}
