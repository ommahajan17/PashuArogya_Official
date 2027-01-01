class HealthObservation {
  HealthObservation({
    required this.animal,
    required this.symptoms,
    required this.createdAt,
  });
  final String animal;
  final String symptoms;
  final DateTime createdAt;
}
