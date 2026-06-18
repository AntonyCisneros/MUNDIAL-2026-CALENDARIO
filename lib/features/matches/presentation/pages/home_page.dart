import 'package:flutter/material.dart';
import 'package:api_mundial/core/config/api_config.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/data/datasources/matches_remote_datasource.dart';
import 'package:api_mundial/features/matches/data/repositories/matches_repository_impl.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';
import 'package:api_mundial/features/matches/presentation/widgets/date_strip.dart';
import 'package:api_mundial/features/matches/presentation/widgets/match_card.dart';
import 'package:api_mundial/features/matches/presentation/pages/match_detail_page.dart';
import 'package:api_mundial/features/matches/presentation/pages/team_detail_page.dart';

class HomePage extends StatefulWidget {
  final MatchesRepo? repository; const HomePage({super.key, this.repository});
  @override State<HomePage> createState() => _HS();
}

class _HS extends State<HomePage> {
  late final MatchesRepo _repo; late DateTime _sel; int _tab = 0;
  List<MatchE> _matches = []; List<TeamE> _teams = []; List<GroupE> _groups = []; List<StadiumE> _stadiums = []; List<SquadE> _squads = [];
  bool _loading = true; Failure? _err;

  @override void initState() { super.initState(); _repo = widget.repository ?? MatchesRepoImpl(d: RemoteDsImpl()); _sel = _c(DateTime.now()); _load(); }
  DateTime _c(DateTime d) { if(d.isBefore(ApiConfig.start)) return ApiConfig.start; if(d.isAfter(ApiConfig.end)) return ApiConfig.end; return d; }

  Future<void> _load() async {
    setState(() { _loading = true; _err = null; });
    try {
      final (m, me) = await _repo.getMatches(); if (me == null) _matches = m ?? [];
      final (t, te) = await _repo.getTeams(); if (te == null) _teams = t ?? [];
      final (g, ge) = await _repo.getGroups(); if (ge == null) _groups = g ?? [];
      final (st, ste) = await _repo.getStadiums(); if (ste == null) _stadiums = st ?? [];
      final (sq, sqe) = await _repo.getSquads(); if (sqe == null) _squads = sq ?? [];
      if (mounted) setState(() { _loading = false; _err = me ?? te ?? ge ?? ste ?? sqe; });
    } catch (e) { if (mounted) setState(() { _loading = false; _err = UnknownFailure(message: e.toString()); }); }
  }

  List<MatchE> _for(DateTime d) => _matches.where((m) => m.date.year == d.year && m.date.month == d.month && m.date.day == d.day).toList();
  void _toDetail(MatchE m) { Navigator.push(context, MaterialPageRoute(builder: (_) => MatchDetailPage(match: m, teams: _teams, stadiums: _stadiums))); }

  Future<void> _openDatePicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _sel,
      firstDate: ApiConfig.start,
      lastDate: ApiConfig.end,
      helpText: 'Selecciona una fecha',
      cancelText: 'Cancelar',
      confirmText: 'Ver partidos',
      builder: (ctx, child) => Theme(data: Theme.of(context).copyWith(dialogTheme: DialogThemeData(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))), child: child!),
    );
    if (picked != null) setState(() => _sel = picked);
  }

  @override Widget build(BuildContext c) {
    final t = Theme.of(c);
    return Scaffold(
      appBar: AppBar(title: Row(children: [Icon(Icons.menu, size: 20, color: t.colorScheme.primary), const SizedBox(width: 12), const Text('WORLD CUP', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, letterSpacing: -0.5, color: Color(0xFF151C27)))]), actions: [IconButton(icon: Icon(Icons.calendar_month, color: t.colorScheme.primary), onPressed: _openDatePicker, tooltip: 'Seleccionar fecha')], backgroundColor: t.colorScheme.surface, surfaceTintColor: Colors.transparent),
      body: _tab == 1 ? StandingsV(groups: _groups, teams: _teams) : _tab == 2 ? ScorersV(matches: _matches) : _tab == 3 ? TeamsV(squads: _squads, teams: _teams) : _matchesTab(t),
      bottomNavigationBar: BottomNavigationBar(currentIndex: _tab, onTap: (i) => setState(() => _tab = i), items: const [
        BottomNavigationBarItem(icon: Icon(Icons.calendar_today, size: 20), label: 'Matches'),
        BottomNavigationBarItem(icon: Icon(Icons.format_list_numbered, size: 20), label: 'Standings'),
        BottomNavigationBarItem(icon: Icon(Icons.star, size: 20), label: 'Scorers'),
        BottomNavigationBarItem(icon: Icon(Icons.flag, size: 20), label: 'Teams'),
      ]),
    );
  }

  Widget _matchesTab(ThemeData t) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_err != null) return _e(_err!);
    final m = _for(_sel); final live = m.where((x) => x.isLive).toList(); final up = m.where((x) => !x.hasStarted).toList(); final fin = m.where((x) => x.hasStarted && !x.isLive).toList();
    final slivers = <Widget>[SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.only(top: 48, bottom: 12), child: DateStrip(selectedDate: _sel, onDateSelected: (d) => setState(() => _sel = _c(d)))))];
    if (m.isEmpty) { slivers.add(SliverFillRemaining(child: _empty(t))); return CustomScrollView(slivers: slivers); }
    final w = <Widget>[];
    if (live.isNotEmpty) { w.addAll([_h(t, 'En Directo', true), ...live.map((x) => Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: MatchCard(match: x, onTap: () => _toDetail(x))))]); }
    if (up.isNotEmpty) { w.addAll([_h(t, 'Proximos', false), ...up.map((x) => Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: MatchCard(match: x, onTap: () => _toDetail(x))))]); }
    if (fin.isNotEmpty) { w.addAll([_h(t, 'Finalizados', false), ...fin.map((x) => Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: MatchCard(match: x, onTap: () => _toDetail(x))))]); }
    w.add(const SizedBox(height: 96)); slivers.add(SliverList(delegate: SliverChildListDelegate(w))); return CustomScrollView(slivers: slivers);
  }

  Widget _h(ThemeData t, String l, bool live) => Padding(padding: const EdgeInsets.fromLTRB(24, 32, 24, 16), child: Row(children: [Text(l, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.colorScheme.onSurface, letterSpacing: -0.5)), if (live) ...[const SizedBox(width: 10), _liveB(t)]]));
  Widget _liveB(ThemeData t) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: t.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)), child: Row(mainAxisSize: MainAxisSize.min, children: [const _PulseDot(), const SizedBox(width: 4), const Text('LIVE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF93000A)))]));
  Widget _empty(ThemeData t) => Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(mainAxisSize: MainAxisSize.min, children: [Container(width: 96, height: 96, decoration: BoxDecoration(color: t.colorScheme.primaryFixed, shape: BoxShape.circle), child: Icon(Icons.sports_soccer, size: 44, color: t.colorScheme.onPrimaryFixed)), const SizedBox(height: 24), Text('No hay partidos\nen esta fecha', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400, color: t.colorScheme.onSurface))])));

  Widget _e(Failure f) { String m; IconData i; switch (f) { case NetworkFailure(): m = 'Error de red'; i = Icons.wifi_off; case TimeoutFailure(): m = 'Tiempo agotado'; i = Icons.timer_off; case ApiKeyFailure(): m = 'API Key invalida'; i = Icons.key_off; case ServerFailure(): m = 'Error (${f.statusCode})'; i = Icons.cloud_off; case UnknownFailure(): m = f.message; i = Icons.error_outline; } return Center(child: Padding(padding: const EdgeInsets.all(40), child: Column(mainAxisSize: MainAxisSize.min, children: [Container(width: 80, height: 80, decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, shape: BoxShape.circle), child: Icon(i, size: 36, color: Theme.of(context).colorScheme.error)), const SizedBox(height: 20), Text(m, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error)), const SizedBox(height: 28), FilledButton.icon(onPressed: _load, icon: const Icon(Icons.refresh, size: 18), label: const Text('Reintentar'))]))); }
}

class _PulseDot extends StatefulWidget { const _PulseDot(); @override State<_PulseDot> createState() => _PDS(); }
class _PDS extends State<_PulseDot> with SingleTickerProviderStateMixin { late final AnimationController _c; late final Animation<double> _a; @override void initState() { super.initState(); _c = AnimationController(duration: const Duration(milliseconds: 800), vsync: this)..repeat(reverse: true); _a = Tween<double>(begin: 0.5, end: 1.0).animate(_c); } @override void dispose() { _c.dispose(); super.dispose(); } @override Widget build(BuildContext c) => AnimatedBuilder(animation: _a, builder: (_, child) => Opacity(opacity: _a.value, child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFFBA1A1A), shape: BoxShape.circle)))); }

class StandingsV extends StatelessWidget {
  final List<GroupE> groups; final List<TeamE> teams; const StandingsV({super.key, required this.groups, required this.teams});
  String _n(String id) => teams.firstWhere((t) => t.id == id, orElse: () => TeamE(id: '', name: '?', fifaCode: '', flag: '', group: '')).name;
  String _f(String id) => teams.firstWhere((t) => t.id == id, orElse: () => TeamE(id: '', name: '?', fifaCode: '', flag: '', group: '')).flag;

  @override Widget build(BuildContext c) => Padding(padding: const EdgeInsets.fromLTRB(20, 32, 20, 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Posiciones', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5)), const SizedBox(height: 20),
    Expanded(child: ListView(children: groups.map((g) => _gt(g, c)).toList())),
  ]));

  Widget _gt(GroupE g, BuildContext c) {
    final t = Theme.of(c);
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(14), border: Border.all(color: t.colorScheme.outlineVariant.withAlpha(100))),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), color: t.colorScheme.surfaceContainerLow, child: Text('Grupo ${g.name}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.colorScheme.onSurface, letterSpacing: 0.3))),
        SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(
          columnSpacing: 10, horizontalMargin: 14, dataRowMinHeight: 40, dataRowMaxHeight: 44,
          headingTextStyle: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: t.colorScheme.onSurfaceVariant, letterSpacing: 0.3),
          dataTextStyle: TextStyle(fontSize: 12, color: t.colorScheme.onSurface), columns: const [
        DataColumn(label: Text('#')), DataColumn(label: Text('Equipo')), DataColumn(label: Text('PJ'), numeric: true), DataColumn(label: Text('G'), numeric: true), DataColumn(label: Text('E'), numeric: true), DataColumn(label: Text('P'), numeric: true), DataColumn(label: Text('GF'), numeric: true), DataColumn(label: Text('GC'), numeric: true), DataColumn(label: Text('DG'), numeric: true), DataColumn(label: Text('PTS'), numeric: true),
      ], rows: g.teams.map((r) {
        return DataRow(cells: [DataCell(Text('${g.teams.indexOf(r) + 1}')), DataCell(Row(children: [Image.network(_f(r.teamId), width: 18, height: 12, errorBuilder: (cc, o, s) => const SizedBox(width: 18)), const SizedBox(width: 6), Expanded(child: Text(_n(r.teamId), overflow: TextOverflow.ellipsis))])), DataCell(Center(child: Text('${r.mp}'))), DataCell(Center(child: Text('${r.w}'))), DataCell(Center(child: Text('${r.d}'))), DataCell(Center(child: Text('${r.l}'))), DataCell(Center(child: Text('${r.gf}'))), DataCell(Center(child: Text('${r.ga}'))), DataCell(Center(child: Text('${r.gd}'))), DataCell(Center(child: Text('${r.pts}', style: const TextStyle(fontWeight: FontWeight.w700))))]);
      }).toList())),
    ]));
  }
}

class ScorersV extends StatelessWidget {
  final List<MatchE> matches; const ScorersV({super.key, required this.matches});
  @override Widget build(BuildContext c) {
    final map = <String, int>{};
    for (final m in matches) { for (final s in [...m.homeScorers, ...m.awayScorers]) { map[s.player] = (map[s.player] ?? 0) + 1; } }
    final list = map.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Padding(padding: const EdgeInsets.fromLTRB(20, 32, 20, 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Goleadores', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5)), const SizedBox(height: 20),
      Expanded(child: ListView.builder(itemCount: list.length, itemBuilder: (_, i) {
        final e = list[i];
        return Padding(padding: const EdgeInsets.only(bottom: 8), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), decoration: BoxDecoration(color: Theme.of(c).colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(c).colorScheme.outlineVariant.withAlpha(100))), child: Row(children: [
          SizedBox(width: 26, child: Text('${i + 1}', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(c).colorScheme.primary, letterSpacing: -0.3))), const SizedBox(width: 10),
          Expanded(child: Text(e.key, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: const Color(0xFF2E7D32).withAlpha(20), borderRadius: BorderRadius.circular(6)), child: Text('${e.value}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2E7D32)))),
        ])));
      })),
    ]));
  }
}

class TeamsV extends StatelessWidget {
  final List<SquadE> squads; final List<TeamE> teams; const TeamsV({super.key, required this.squads, required this.teams});

  String? _flag(String name) { try { return teams.firstWhere((t) => t.name.toLowerCase() == name.toLowerCase()).flag; } catch (_) { return null; } }

  @override Widget build(BuildContext c) {
    final sorted = List<SquadE>.from(squads)..sort((a, b) => a.name.compareTo(b.name));
    return Padding(padding: const EdgeInsets.fromLTRB(20, 32, 20, 24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Selecciones', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: -0.5)), const SizedBox(height: 20),
      Expanded(child: ListView.builder(itemCount: sorted.length, itemBuilder: (_, i) {
        final s = sorted[i]; final flag = _flag(s.name);
        return Padding(padding: const EdgeInsets.only(bottom: 8), child: InkWell(borderRadius: BorderRadius.circular(12), onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => TeamDetailPage(squad: s, flag: flag))), child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12), decoration: BoxDecoration(color: Theme.of(c).colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: Theme.of(c).colorScheme.outlineVariant.withAlpha(100))), child: Row(children: [
          if (flag != null) Image.network(flag, width: 40, height: 28, errorBuilder: (cc, o, s2) => const Icon(Icons.shield, size: 24)) else const Icon(Icons.shield, size: 24),
          const SizedBox(width: 14), Expanded(child: Text(s.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          Icon(Icons.chevron_right, size: 20, color: Theme.of(c).colorScheme.onSurfaceVariant),
        ]))));
      })),
    ]));
  }
}
