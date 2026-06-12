/// Appointment entity for clinic visits.
class Appointment {
  const Appointment({
    required this.id,
    required this.animalId,
    required this.dateTime,
    required this.reason,
    this.notes,
    this.animalName,
  });

  final int id;
  final int animalId;
  final DateTime dateTime;
  final String reason;
  final String? notes;
  final String? animalName;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final dateRaw = json['dateTime'] ?? json['date_time'] ?? json['scheduledAt'];
    return Appointment(
      id: _asInt(json['id']),
      animalId: _asInt(json['animalId'] ?? json['animal_id']),
      dateTime: DateTime.parse(dateRaw.toString()),
      reason: json['reason']?.toString() ?? '',
      notes: json['notes']?.toString(),
      animalName: json['animalName']?.toString() ?? json['animal_name']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'animalId': animalId,
        'dateTime': dateTime.toIso8601String(),
        'reason': reason,
        if (notes != null) 'notes': notes,
      };

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
