import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pashuarogya_mobile_app/Model/animals/animal.dart';
import 'package:pashuarogya_mobile_app/Model/goshala/goshala_daily_care_model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  test('an unrecorded past day is not reported as missed care', () {
    final repository = GoshalaDailyCareRepository.instance;
    repository.resetForTesting();
    final animal = Animal(
      id: 'animal-1',
      name: 'Gauri',
      species: 'Cow',
      breed: 'Gir',
      age: '4 years',
      gender: 'Female',
      status: 'Healthy',
    );

    expect(repository.getTasksForDate(animal, DateTime(2020, 1, 1)), isEmpty);
  });
}
