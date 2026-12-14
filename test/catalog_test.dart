import 'package:flutter_test/flutter_test.dart';
import 'package:stenofit/domain/models/catalog.dart';
import 'package:stenofit/ui/features/anatomy/view/rig.dart';

void main() {
  test('all records resolve muscle and equipment identifiers', () {
    expect(catalog.length, 50);
    for (final e in catalog.values) {
      expect(e.fields.length, 11, reason: e.id);
      expect(muscles.keys, containsAll(e.targets));
      expect(equipment.keys, containsAll(e.gear));
    }
  });
  test('combined filters and bench substitution', () {
    final e = catalog['dbbench']!;
    expect(
      e.matches(
        query: 'flat',
        movement: 'Push',
        muscle: 'tri',
        difficulty: 'Intermediate',
        available: {'db', 'incline'},
      ),
      isTrue,
    );
    expect(e.matches(available: {'db'}), isFalse);
    expect(e.matches(muscle: 'bi'), isFalse);
  });
}
