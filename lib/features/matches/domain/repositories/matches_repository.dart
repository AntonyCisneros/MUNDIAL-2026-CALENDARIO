import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';
import 'package:api_mundial/features/matches/domain/entities/team_entity.dart';

abstract class MatchesRepository {
  Future<(List<MatchEntity>?, Failure?)> getMatchesByDate(DateTime date);

  Future<(MatchEntity?, Failure?)> getMatchById(int id);

  Future<(TeamEntity?, Failure?)> getTeamById(int id);
}
