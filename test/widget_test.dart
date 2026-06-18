import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:api_mundial/app.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';

class _S implements MatchesRepo {
  @override Future<(List<MatchE>?, Failure?)> getMatches() async => (<MatchE>[], null);
  @override Future<(List<TeamE>?, Failure?)> getTeams() async => (<TeamE>[], null);
  @override Future<(List<GroupE>?, Failure?)> getGroups() async => (<GroupE>[], null);
  @override Future<(List<StadiumE>?, Failure?)> getStadiums() async => (<StadiumE>[], null);
  @override Future<(List<SquadE>?, Failure?)> getSquads() async => (<SquadE>[], null);
}

void main() { testWidgets('App renders', (tester) async { await initializeDateFormatting('es'); await tester.pumpWidget(MundialApp(repository: _S())); await tester.pumpAndSettle(); expect(find.text('WORLD CUP'), findsOneWidget); }); }
