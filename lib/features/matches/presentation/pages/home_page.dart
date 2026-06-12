import 'package:flutter/material.dart';
import 'package:api_mundial/core/config/api_config.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/data/datasources/matches_remote_datasource.dart';
import 'package:api_mundial/features/matches/data/repositories/matches_repository_impl.dart';
import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';
import 'package:api_mundial/features/matches/presentation/pages/match_detail_page.dart';
import 'package:api_mundial/features/matches/presentation/widgets/date_strip.dart';
import 'package:api_mundial/features/matches/presentation/widgets/match_card.dart';

class HomePage extends StatefulWidget {
  final MatchesRepository? repository;

  const HomePage({super.key, this.repository});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final MatchesRepository _repository;
  late DateTime _selectedDate;
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? MatchesRepositoryImpl(datasource: MatchesRemoteDatasourceImpl());
    _selectedDate = _clampDate(DateTime.now());
  }

  DateTime _clampDate(DateTime date) {
    if (date.isBefore(ApiConfig.tournamentStart)) return ApiConfig.tournamentStart;
    if (date.isAfter(ApiConfig.tournamentEnd)) return ApiConfig.tournamentEnd;
    return date;
  }

  void _onDateSelected(DateTime date) => setState(() => _selectedDate = _clampDate(date));
  Future<(List<MatchEntity>?, Failure?)> _loadMatches() => _repository.getMatchesByDate(_selectedDate);

  void _navigateToDetail(MatchEntity match) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailPage(matchId: match.id, repository: _repository)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.menu, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            const Text('WORLD CUP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.5, color: Color(0xFF151C27))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 24),
            child: Container(
              width: 40, height: 40,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: theme.colorScheme.outlineVariant)),
              clipBehavior: Clip.antiAlias,
              child: Icon(Icons.person, size: 24, color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      body: FutureBuilder<(List<MatchEntity>?, Failure?)>(
        future: _loadMatches(),
        builder: (context, snapshot) {
          final slivers = <Widget>[
            SliverToBoxAdapter(child: Padding(
              padding: const EdgeInsets.only(top: 48, bottom: 12),
              child: DateStrip(selectedDate: _selectedDate, onDateSelected: _onDateSelected),
            )),
          ];

          if (snapshot.connectionState == ConnectionState.waiting) {
            slivers.add(const SliverFillRemaining(child: Center(child: CircularProgressIndicator())));
            return CustomScrollView(slivers: slivers);
          }

          if (snapshot.hasError) {
            slivers.add(SliverFillRemaining(child: _buildError(UnknownFailure(message: snapshot.error.toString()))));
            return CustomScrollView(slivers: slivers);
          }

          final result = snapshot.data;
          if (result == null) {
            slivers.add(SliverFillRemaining(child: _buildError(const UnknownFailure(message: 'Error inesperado'))));
            return CustomScrollView(slivers: slivers);
          }

          final (matches, failure) = result;
          if (failure != null) {
            slivers.add(SliverFillRemaining(child: _buildError(failure)));
            return CustomScrollView(slivers: slivers);
          }

          if (matches == null || matches.isEmpty) {
            slivers.add(SliverFillRemaining(child: _buildEmpty()));
            return CustomScrollView(slivers: slivers);
          }

          final live = matches.where((m) => m.isLive).toList();
          final upcoming = matches.where((m) => !m.hasStarted).toList();
          final finished = matches.where((m) => m.hasStarted && !m.isLive).toList();

          final widgets = <Widget>[];

          if (live.isNotEmpty) {
            widgets.addAll([
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                child: Row(children: [
                  const Text('En Directo', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [const _PulseDot(), const SizedBox(width: 4), const Text('LIVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF93000A)))]),
                  ),
                ]),
              ),
              ...live.map((m) => Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: MatchCard(match: m, onTap: () => _navigateToDetail(m)))),
            ]);
          }

          if (upcoming.isNotEmpty) {
            widgets.addAll([
              const Padding(padding: EdgeInsets.fromLTRB(24, 48, 24, 24), child: Text('Prximos Partidos', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600))),
              ...upcoming.map((m) => Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: MatchCard(match: m, onTap: () => _navigateToDetail(m)))),
            ]);
          }

          if (finished.isNotEmpty) {
            widgets.addAll([
              const Padding(padding: EdgeInsets.fromLTRB(24, 48, 24, 24), child: Text('Finalizados', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w600))),
              ...finished.map((m) => Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: MatchCard(match: m, onTap: () => _navigateToDetail(m)))),
            ]);
          }

          widgets.add(const SizedBox(height: 96));

          slivers.add(SliverList(delegate: SliverChildListDelegate(widgets)));
          return CustomScrollView(slivers: slivers);
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentTab,
        onTap: (i) => setState(() => _currentTab = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today, size: 20), label: 'Matches'),
          BottomNavigationBarItem(icon: Icon(Icons.format_list_numbered, size: 20), label: 'Standings'),
          BottomNavigationBarItem(icon: Icon(Icons.flag, size: 20), label: 'Teams'),
          BottomNavigationBarItem(icon: Icon(Icons.article, size: 20), label: 'News'),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 96, height: 96, decoration: BoxDecoration(color: theme.colorScheme.primaryFixed, shape: BoxShape.circle), child: Icon(Icons.sports_soccer, size: 44, color: theme.colorScheme.onPrimaryFixed)),
            const SizedBox(height: 24),
            Text('No hay partidos\nen esta fecha', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 8),
            Text('Selecciona otro da en la barra de fechas', style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildError(Failure failure) {
    String msg;
    IconData icon;
    switch (failure) {
      case NetworkFailure(): msg = 'Error de red'; icon = Icons.wifi_off; break;
      case TimeoutFailure(): msg = 'Tiempo agotado'; icon = Icons.timer_off; break;
      case ApiKeyFailure(): msg = 'API Key invlida'; icon = Icons.key_off; break;
      case ServerFailure(): msg = 'Error del servidor (${failure.statusCode ?? "N/A"})'; icon = Icons.cloud_off; break;
      case UnknownFailure(): msg = failure.message; icon = Icons.error_outline; break;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 80, height: 80, decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, shape: BoxShape.circle), child: Icon(icon, size: 36, color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 20),
            Text(msg, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 28),
            FilledButton.icon(onPressed: () => setState(() {}), icon: const Icon(Icons.refresh, size: 18), label: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _a;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(duration: const Duration(milliseconds: 800), vsync: this)..repeat(reverse: true);
    _a = Tween<double>(begin: 0.5, end: 1.0).animate(_c);
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(animation: _a, builder: (_, child) => Opacity(opacity: _a.value, child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFBA1A1A), shape: BoxShape.circle))));
  }
}
