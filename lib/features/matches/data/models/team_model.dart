import 'package:api_mundial/features/matches/data/models/player_model.dart';
import 'package:api_mundial/features/matches/domain/entities/team_entity.dart';

class TeamModel {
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
  final List<PlayerModel> squad;

  const TeamModel({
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

  factory TeamModel.fromJson(Map<String, dynamic> json) {
    final coach = json['coach'] as Map<String, dynamic>?;
    final squadList = json['squad'] as List<dynamic>?;

    return TeamModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      shortName: json['shortName'] as String?,
      crest: json['crest'] as String?,
      venue: json['venue'] as String?,
      address: json['address'] as String?,
      website: json['website'] as String?,
      founded: json['founded'] as int?,
      clubColors: json['clubColors'] as String?,
      coachName: coach?['name'] as String?,
      coachNationality: coach?['nationality'] as String?,
      squad: squadList != null
          ? squadList.map((p) => PlayerModel.fromJson(p as Map<String, dynamic>)).toList()
          : [],
    );
  }

  TeamEntity toEntity() {
    return TeamEntity(
      id: id,
      name: name,
      shortName: shortName,
      crest: crest,
      venue: venue,
      address: address,
      website: website,
      founded: founded,
      clubColors: clubColors,
      coachName: coachName,
      coachNationality: coachNationality,
      squad: squad.map((p) => p.toEntity()).toList(),
    );
  }
}
