class PlayerEntity {
  final int id;
  final String name;
  final String? position;
  final String? dateOfBirth;
  final String? nationality;
  final int? shirtNumber;

  const PlayerEntity({
    required this.id,
    required this.name,
    this.position,
    this.dateOfBirth,
    this.nationality,
    this.shirtNumber,
  });
}
