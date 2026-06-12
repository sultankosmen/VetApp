/// Vaccination record and schedule entry for an animal.
class Vaccination {
  const Vaccination({
    required this.id,
    required this.animalId,
    required this.vaccineName,
    required this.administeredDate,
    required this.nextDueDate,
    this.animalName,
  });

  final int id;
  final int animalId;
  final String vaccineName;
  final DateTime administeredDate;
  final DateTime nextDueDate;
  final String? animalName;

  factory Vaccination.fromJson(Map<String, dynamic> json) {
    return Vaccination(
      id: _asInt(json['id']),
      animalId: _asInt(json['animalId'] ?? json['animal_id']),
      vaccineName: json['vaccineName']?.toString() ??
          json['vaccine_name']?.toString() ??
          '',
      administeredDate: DateTime.parse(
        (json['administeredDate'] ?? json['administered_date']).toString(),
      ),
      nextDueDate: DateTime.parse(
        (json['nextDueDate'] ?? json['next_due_date']).toString(),
      ),
      animalName: json['animalName']?.toString() ?? json['animal_name']?.toString(),
    );
  }

  /// True when the next dose is due within [days] days (inclusive).
  bool isUpcoming({int days = 7}) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(nextDueDate.year, nextDueDate.month, nextDueDate.day);
    final diff = due.difference(today).inDays;
    return diff >= 0 && diff <= days;
  }

  bool get isOverdue {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(nextDueDate.year, nextDueDate.month, nextDueDate.day);
    return due.isBefore(today);
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
