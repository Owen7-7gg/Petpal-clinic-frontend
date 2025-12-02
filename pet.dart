class Pet {
  final int? id;
  final int ownerId;
  final String name;
  final String species;
  final String? breed;
  final String gender;
  final String? birthDate;
  final String? notes;

  Pet({
    this.id,
    required this.ownerId,
    required this.name,
    required this.species,
    this.breed,
    this.gender = 'Unknown',
    this.birthDate,
    this.notes,
  });

  factory Pet.fromJson(Map<String, dynamic> json) {
    return Pet(
      id: json['id'],
      ownerId: json['owner_id'],
      name: json['name'],
      species: json['species'],
      breed: json['breed'],
      gender: json['gender'] ?? 'Unknown',
      birthDate: json['birth_date'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'owner_id': ownerId,
      'name': name,
      'species': species,
      'breed': breed,
      'gender': gender,
      'birth_date': birthDate,
      'notes': notes,
    };
  }
}
