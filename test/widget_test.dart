import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:api_mundial/app.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';
import 'package:api_mundial/features/matches/domain/entities/team_entity.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';

class _StubMatchesRepository implements MatchesRepository {
  @override
  Future<(List<MatchEntity>?, Failure?)> getMatchesByDate(DateTime date) async {
    return (<MatchEntity>[], null);
  }

  @override
  Future<(MatchEntity?, Failure?)> getMatchById(int id) async {
    return (
      MatchEntity(
        id: id,
        homeTeam: 'Team A',
        awayTeam: 'Team B',
        status: 'SCHEDULED',
        dateTime: DateTime(2026, 6, 11),
        competitionName: 'FIFA World Cup',
      ),
      null,
    );
  }

  @override
  Future<(TeamEntity?, Failure?)> getTeamById(int id) async {
    return (TeamEntity(id: id, name: 'Team $id', squad: const []), null);
  }
}

void main() {
  testWidgets('App renders home page', (WidgetTester tester) async {
    await initializeDateFormatting('es');
    final repo = _StubMatchesRepository();
    await tester.pumpWidget(MundialApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('WORLD CUP'), findsOneWidget);
    expect(find.text('No hay partidos\nen esta fecha'), findsOneWidget);
  });
}
