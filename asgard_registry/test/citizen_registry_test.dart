import 'package:asgard_registry/core/utils/validators.dart';
import 'package:asgard_registry/features/citizens/data/models/citizen_model.dart';
import 'package:asgard_registry/features/citizens/domain/entities/citizen.dart';
import 'package:asgard_registry/features/citizens/domain/repositories/citizen_repository.dart';
import 'package:asgard_registry/features/citizens/presentation/cubit/citizen_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

const citizen = Citizen(
  id: 7,
  name: 'Jane',
  surname: 'Foster',
  age: 32,
  email: 'jane@example.com',
  occupation: 'Scientist',
  city: 'Asgard',
);

void main() {
  test('validates required fields, age and email', () {
    expect(Validators.requiredField('  '), isNotNull);
    expect(Validators.requiredField(' Jane '), isNull);
    expect(Validators.age('-1'), isNotNull);
    expect(Validators.age('42.5'), isNotNull);
    expect(Validators.age(' 0 '), isNull);
    expect(Validators.email('jane@example'), isNotNull);
    expect(Validators.email(' jane@example.com '), isNull);
  });

  test('SQLite row maps back to a domain entity with the same fields', () {
    final row = CitizenModel.fromEntity(citizen).toMap();
    final decoded = CitizenModel.fromMap(row).toEntity();
    expect(decoded.id, 7);
    expect(decoded.fullName, 'Jane Foster');
    expect(decoded.age, 32);
    expect(decoded.email, citizen.email);
    expect(decoded.occupation, citizen.occupation);
    expect(decoded.city, citizen.city);
  });

  test(
    'CRUD and case-insensitive search keep the loaded list consistent',
    () async {
      final cubit = CitizenCubit(_CitizenRepository());
      addTearDown(cubit.close);
      await cubit.loadCitizens();
      expect(cubit.state.citizens, isEmpty);
      expect(
        await cubit.saveCitizen(
          const Citizen(
            name: 'Jane',
            surname: 'Foster',
            age: 32,
            email: 'jane@example.com',
            occupation: 'Scientist',
            city: 'Asgard',
          ),
        ),
        isTrue,
      );
      expect(cubit.state.citizens.single.id, 7);
      cubit.searchCitizens('  SCIEN ');
      expect(cubit.state.filteredCitizens.single.fullName, 'Jane Foster');
      cubit.searchCitizens('  MIDGARD ');
      expect(cubit.state.filteredCitizens, isEmpty);
      expect(
        await cubit.saveCitizen(
          const Citizen(
            id: 7,
            name: 'Jane',
            surname: 'Foster',
            age: 32,
            email: 'jane@example.com',
            occupation: 'Scientist',
            city: 'Midgard',
          ),
        ),
        isTrue,
      );
      expect(cubit.state.filteredCitizens.single.city, 'Midgard');
      expect(await cubit.deleteCitizen(7), isTrue);
      expect(cubit.state.citizens, isEmpty);
    },
  );
}

class _CitizenRepository implements CitizenRepository {
  @override
  Future<List<Citizen>> getCitizens() async => const [];

  @override
  Future<int> addCitizen(Citizen citizen) async => 7;

  @override
  Future<void> updateCitizen(Citizen citizen) async => expect(citizen.id, 7);

  @override
  Future<void> deleteCitizen(int id) async => expect(id, 7);
}
