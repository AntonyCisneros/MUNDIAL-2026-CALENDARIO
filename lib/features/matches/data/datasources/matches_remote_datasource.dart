import 'package:dio/dio.dart';
import 'package:api_mundial/core/config/api_config.dart';
import 'package:api_mundial/core/dio/dio_client.dart';
import 'package:api_mundial/features/matches/data/models/match_model.dart';
import 'package:api_mundial/features/matches/data/models/team_model.dart';

abstract interface class MatchesRemoteDatasource {
  Future<List<MatchModel>> getFixturesByDate(String date);

  Future<MatchModel> getFixtureById(int id);

  Future<TeamModel> getTeamById(int id);
}

final class MatchesRemoteDatasourceImpl implements MatchesRemoteDatasource {
  final Dio _dio;

  MatchesRemoteDatasourceImpl({Dio? dio})
    : _dio = dio ?? DioClient.instance;

  @override
  Future<List<MatchModel>> getFixturesByDate(String date) async {
    final response = await _dio.get(
      '/competitions/${ApiConfig.worldCupCode}/matches',
      queryParameters: {
        'dateFrom': date,
        'dateTo': date,
        'season': ApiConfig.worldCupSeason.toString(),
      },
    );

    final data = response.data as Map<String, dynamic>;
    final matches = data['matches'] as List<dynamic>?;

    if (matches == null || matches.isEmpty) {
      return [];
    }

    return MatchModel.fromJsonList(matches);
  }

  @override
  Future<MatchModel> getFixtureById(int id) async {
    final response = await _dio.get('/matches/$id');

    final data = response.data as Map<String, dynamic>;

    if (data.containsKey('match')) {
      return MatchModel.fromJson(data['match'] as Map<String, dynamic>);
    }

    return MatchModel.fromJson(data);
  }

  @override
  Future<TeamModel> getTeamById(int id) async {
    final response = await _dio.get('/teams/$id');
    final data = response.data as Map<String, dynamic>;
    return TeamModel.fromJson(data);
  }
}
