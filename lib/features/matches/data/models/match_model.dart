import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';

class MatchModel {
  final int id;
  final int? homeTeamId;
  final int? awayTeamId;
  final String homeTeam;
  final String awayTeam;
  final String? homeTeamTla;
  final String? awayTeamTla;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int? homeScore;
  final int? awayScore;
  final String status;
  final DateTime dateTime;
  final String? venue;
  final String? group;
  final String? stage;
  final String competitionName;

  const MatchModel({
    required this.id,
    this.homeTeamId,
    this.awayTeamId,
    required this.homeTeam,
    required this.awayTeam,
    this.homeTeamTla,
    this.awayTeamTla,
    this.homeTeamLogo,
    this.awayTeamLogo,
    this.homeScore,
    this.awayScore,
    required this.status,
    required this.dateTime,
    this.venue,
    this.group,
    this.stage,
    required this.competitionName,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    final homeTeam = json['homeTeam'] as Map<String, dynamic>;
    final awayTeam = json['awayTeam'] as Map<String, dynamic>;
    final score = json['score'] as Map<String, dynamic>?;
    final fullTime = score?['fullTime'] as Map<String, dynamic>?;

    return MatchModel(
      id: json['id'] as int,
      homeTeamId: homeTeam['id'] as int?,
      awayTeamId: awayTeam['id'] as int?,
      homeTeam: homeTeam['name'] as String? ?? 'TBD',
      awayTeam: awayTeam['name'] as String? ?? 'TBD',
      homeTeamTla: homeTeam['tla'] as String?,
      awayTeamTla: awayTeam['tla'] as String?,
      homeTeamLogo: homeTeam['crest'] as String?,
      awayTeamLogo: awayTeam['crest'] as String?,
      homeScore: fullTime?['home'] as int?,
      awayScore: fullTime?['away'] as int?,
      status: json['status'] as String? ?? 'SCHEDULED',
      dateTime: DateTime.parse(json['utcDate'] as String),
      venue: json['venue'] as String?,
      group: json['group'] as String?,
      stage: json['stage'] as String?,
      competitionName: 'FIFA World Cup',
    );
  }

  MatchEntity toEntity() {
    return MatchEntity(
      id: id,
      homeTeamId: homeTeamId,
      awayTeamId: awayTeamId,
      homeTeam: homeTeam,
      awayTeam: awayTeam,
      homeTeamTla: homeTeamTla,
      awayTeamTla: awayTeamTla,
      homeTeamLogo: homeTeamLogo,
      awayTeamLogo: awayTeamLogo,
      homeScore: homeScore,
      awayScore: awayScore,
      status: status,
      dateTime: dateTime,
      venue: venue,
      group: group,
      stage: stage,
      competitionName: competitionName,
    );
  }

  static List<MatchModel> fromJsonList(List<dynamic> jsonList) {
    return jsonList
        .map((json) => MatchModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
