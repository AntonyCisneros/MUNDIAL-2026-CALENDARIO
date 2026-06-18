import 'package:dio/dio.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/data/datasources/matches_remote_datasource.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';

final class MatchesRepoImpl implements MatchesRepo {
  final RemoteDs _d; MatchesRepoImpl({required RemoteDs d}) : _d = d;

  @override Future<(List<MatchE>?, Failure?)> getMatches() async { try { return (await _d.getMatches(), null); } on DioException catch(e) { return (null, _map(e)); } catch(e) { return (null, UnknownFailure(message:e.toString())); } }
  @override Future<(List<TeamE>?, Failure?)> getTeams() async { try { return (await _d.getTeams(), null); } on DioException catch(e) { return (null, _map(e)); } catch(e) { return (null, UnknownFailure(message:e.toString())); } }
  @override Future<(List<GroupE>?, Failure?)> getGroups() async { try { return (await _d.getGroups(), null); } on DioException catch(e) { return (null, _map(e)); } catch(e) { return (null, UnknownFailure(message:e.toString())); } }
  @override Future<(List<StadiumE>?, Failure?)> getStadiums() async { try { return (await _d.getStadiums(), null); } on DioException catch(e) { return (null, _map(e)); } catch(e) { return (null, UnknownFailure(message:e.toString())); } }
  @override Future<(List<SquadE>?, Failure?)> getSquads() async { try { return (await _d.getSquads(), null); } on DioException catch(e) { return (null, _map(e)); } catch(e) { return (null, UnknownFailure(message:e.toString())); } }

  Failure _map(DioException e) { switch(e.type) { case DioExceptionType.connectionTimeout: case DioExceptionType.sendTimeout: case DioExceptionType.receiveTimeout: return const TimeoutFailure(); case DioExceptionType.connectionError: return const NetworkFailure(); case DioExceptionType.badResponse: final sc=e.response?.statusCode; if(sc==403||sc==401)return const ApiKeyFailure(); if(sc==429)return ServerFailure(statusCode:sc, message:'Limite excedido'); return ServerFailure(statusCode:sc, message:'Error $sc'); default: return UnknownFailure(message:e.message??'Error'); } }
}
