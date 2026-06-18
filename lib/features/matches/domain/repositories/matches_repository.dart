import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';

abstract class MatchesRepo {
  Future<(List<MatchE>?, Failure?)> getMatches();
  Future<(List<TeamE>?, Failure?)> getTeams();
  Future<(List<GroupE>?, Failure?)> getGroups();
  Future<(List<StadiumE>?, Failure?)> getStadiums();
  Future<(List<SquadE>?, Failure?)> getSquads();
}
