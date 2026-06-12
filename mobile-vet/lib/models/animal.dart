/// Animal entity returned from the veterinary API.
class Animal {
  const Animal({
    required this.id,
    required this.name,
    required this.species,
    required this.breed,
    required this.age,
    required this.ownerId,
  });

  final int id;
  final String name;
  final String species;
  final String breed;
  final int age;
  final int ownerId;

  factory Animal.fromJson(Map<String, dynamic> json) {
    return Animal(
      id: _asInt(json['id']),
      name: json['name']?.toString() ?? '',
      species: json['species']?.toString() ?? '',
      breed: json['breed']?.toString() ?? '',
      age: _asInt(json['age']),
      ownerId: _asInt(json['ownerId'] ?? json['owner_id']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'species': species,
        'breed': breed,
        'age': age,
        'ownerId': ownerId,
      };

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
