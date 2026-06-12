import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/data/datasources/matches_remote_datasource.dart';
import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';
import 'package:api_mundial/features/matches/domain/entities/team_entity.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';

final class MatchesRepositoryImpl implements MatchesRepository {
  final MatchesRemoteDatasource _datasource;

  MatchesRepositoryImpl({required MatchesRemoteDatasource datasource})
    : _datasource = datasource;

  @override
  Future<(List<MatchEntity>?, Failure?)> getMatchesByDate(DateTime date) async {
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final models = await _datasource.getFixturesByDate(dateStr);
      final entities = models.map((m) => m.toEntity()).toList();
      return (entities, null);
    } on DioException catch (e) {
      return (null, _mapDioException(e));
    } catch (e) {
      return (null, UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<(MatchEntity?, Failure?)> getMatchById(int id) async {
    try {
      final model = await _datasource.getFixtureById(id);
      return (model.toEntity(), null);
    } on DioException catch (e) {
      return (null, _mapDioException(e));
    } catch (e) {
      return (null, UnknownFailure(message: e.toString()));
    }
  }

  @override
  Future<(TeamEntity?, Failure?)> getTeamById(int id) async {
    try {
      final model = await _datasource.getTeamById(id);
      return (model.toEntity(), null);
    } on DioException catch (e) {
      return (null, _mapDioException(e));
    } catch (e) {
      return (null, UnknownFailure(message: e.toString()));
    }
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final data = e.response?.data;
        String message = 'Error del servidor (status: $statusCode)';

        if (data is Map<String, dynamic> && data.containsKey('message')) {
          message = data['message'].toString();
        }

        if (statusCode == 403 || statusCode == 401) {
          return ApiKeyFailure();
        }
        if (statusCode == 429) {
          return ServerFailure(
            statusCode: statusCode,
            message: 'Lmite de peticiones excedido. Espera un minuto.',
          );
        }
        return ServerFailure(statusCode: statusCode, message: message);
      default:
        return UnknownFailure(message: e.message ?? 'Error desconocido');
    }
  }
}
