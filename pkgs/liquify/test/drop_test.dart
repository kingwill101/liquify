import 'package:liquify/liquify.dart';
import 'package:test/test.dart';

void main() {
  Map<String, dynamic> data = {
    'name': PersonDrop(firstName: "John", lastName: "Jones"),
  };

  group('Drop', () {
    test('looks up dotted paths through maps and drops', () {
      final drop = _TestDrop()
        ..attrs = {
          'person': {'address': AddressDrop(), 'active': false},
        };

      expect(drop.get('person.address.country'), 'U.S.A');
      expect(drop['person.active'], isFalse);
    });

    test('returns null for missing and null path segments', () {
      final drop = _TestDrop()
        ..attrs = {
          'person': {'address': null},
        };

      expect(drop['person.country'], isNull);
      expect(drop['missing.country'], isNull);
      expect(drop['person.address.country'], isNull);
    });

    test('properties', () async {
      expect(
        Template.parse('{{ name.lastName }}', data: data).render(),
        equals('Jones'),
      );
    });

    test('nesting', () async {
      var template = Template.parse(
        '{{ name.address.country }}',
        data: data,
      ).render();
      expect(template, equals('U.S.A'));
    });

    test('invokable', () async {
      expect(
        Template.parse('{{ name.first }} {{ name.last }}', data: data).render(),
        equals('John Jones'),
      );
    });
  });
}

class _TestDrop extends Drop {}

class AddressDrop extends Drop {
  @override
  Map<String, dynamic> get attrs => {"country": "U.S.A"};
}

class PersonDrop extends Drop {
  String firstName;
  String lastName;

  PersonDrop({required this.firstName, required this.lastName});

  String fullName() {
    return '$firstName $lastName';
  }

  @override
  Map<String, dynamic> get attrs => {
    "firstName": firstName,
    "lastName": lastName,
    "fullName": fullName(),
    "address": AddressDrop(),
  };

  @override
  List<Symbol> get invokable => [...super.invokable, #first, #last];

  @override
  invoke(Symbol symbol) {
    switch (symbol) {
      case #first:
        return firstName;
      case #last:
        return lastName;
      default:
        return liquidMethodMissing(symbol);
    }
  }
}
