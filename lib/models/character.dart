
class Character {
  final int id;
  String name;
  String status;
  String species;
  String type;
  String gender;
  String origin;
  String location;
  String image;

  Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.image,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'],
      name: json['name'] ?? "Unknown",
      status: json['status'] ?? "unknown",
      species: json['species'] ?? "unknown",
      type: json['type'] ?? '',
      gender: json['gender'] ?? "unknown",
      origin: json['origin']?['name'] ?? "unknown",
      location: json['location']?['name'] ?? "unknown",
      image: json['image'] ?? "",
    );
  }
}