import '../../Model/health/health_observation.dart';

class HealthController {
  final List<HealthObservation> observations = [];
  void add(String animal, String symptoms) {
    observations.insert(
      0,
      HealthObservation(
        animal: animal,
        symptoms: symptoms,
        createdAt: DateTime.now(),
      ),
    );
  }
}
