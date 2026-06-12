import 'package:api_mundial/features/matches/domain/entities/player_entity.dart';

class PlayerModel {
  final int id;
  final String name;
  final String? position;
  final String? dateOfBirth;
  final String? nationality;
  final int? shirtNumber;

  const PlayerModel({
    required this.id,
    required this.name,
    this.position,
    this.dateOfBirth,
    this.nationality,
    this.shirtNumber,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) {
    return PlayerModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      position: json['position'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      nationality: json['nationality'] as String?,
      shirtNumber: json['shirtNumber'] as int?,
    );
  }

  PlayerEntity toEntity() {
    return PlayerEntity(
      id: id,
      name: name,
      position: position,
      dateOfBirth: dateOfBirth,
      nationality: nationality,
      shirtNumber: shirtNumber,
    );
  }
}
