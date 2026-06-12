import 'package:api_mundial/features/matches/domain/entities/player_entity.dart';

class TeamEntity {
  final int id;
  final String name;
  final String? shortName;
  final String? crest;
  final String? venue;
  final String? address;
  final String? website;
  final int? founded;
  final String? clubColors;
  final String? coachName;
  final String? coachNationality;
  final List<PlayerEntity> squad;

  const TeamEntity({
    required this.id,
    required this.name,
    this.shortName,
    this.crest,
    this.venue,
    this.address,
    this.website,
    this.founded,
    this.clubColors,
    this.coachName,
    this.coachNationality,
    this.squad = const [],
  });
}
