import 'package:api_mundial/core/dio/dio_client.dart';
import 'package:api_mundial/features/matches/data/models/models.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';

abstract interface class RemoteDs {
  Future<List<MatchE>> getMatches();
  Future<List<TeamE>> getTeams();
  Future<List<GroupE>> getGroups();
  Future<List<StadiumE>> getStadiums();
  Future<List<SquadE>> getSquads();
}

final class RemoteDsImpl implements RemoteDs {

  @override Future<List<MatchE>> getMatches() async {
    final r = await DioClient.wc.get('/get/games');
    final list = ((r.data as Map<String,dynamic>)['games'] as List<dynamic>?) ?? [];
    return MatchM.fromList(list);
  }

  @override Future<List<TeamE>> getTeams() async {
    final r = await DioClient.wc.get('/get/teams');
    final list = ((r.data as Map<String,dynamic>)['teams'] as List<dynamic>?) ?? [];
    return TeamM.fromList(list);
  }

  @override Future<List<GroupE>> getGroups() async {
    final r = await DioClient.wc.get('/get/groups');
    final list = ((r.data as Map<String,dynamic>)['groups'] as List<dynamic>?) ?? [];
    return GroupM.fromList(list);
  }

  @override Future<List<StadiumE>> getStadiums() async {
    final r = await DioClient.wc.get('/get/stadiums');
    final list = ((r.data as Map<String,dynamic>)['stadiums'] as List<dynamic>?) ?? [];
    return list.map((j) => StadiumM.fromJson(j as Map<String,dynamic>).toE()).toList();
  }

  @override Future<List<SquadE>> getSquads() async {
    final r = await DioClient.fd.get('/competitions/WC/teams', queryParameters: {'season': '2026'});
    final list = ((r.data as Map<String,dynamic>)['teams'] as List<dynamic>?) ?? [];
    return list.map((j) => SquadM.fromJson(j as Map<String,dynamic>).toE()).toList();
  }
}
