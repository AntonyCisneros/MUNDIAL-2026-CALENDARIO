import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';

class MatchDetailPage extends StatelessWidget {
  final MatchE match; final List<TeamE> teams; final List<StadiumE> stadiums;
  const MatchDetailPage({super.key, required this.match, required this.teams, required this.stadiums});

  TeamE? _t(String id) { try { return teams.firstWhere((t) => t.id == id); } catch (_) { return null; } }
  StadiumE? _s(String? id) { if (id == null) return null; try { return stadiums.firstWhere((s) => s.id == id); } catch (_) { return null; } }

  @override Widget build(BuildContext c) {
    final t = Theme.of(c); final ht = _t(match.homeId); final at = _t(match.awayId); final st = _s(match.stadiumId);
    return Scaffold(backgroundColor: t.colorScheme.surfaceContainerLowest, appBar: AppBar(title: const Text('Detalle'), backgroundColor: t.colorScheme.surfaceContainerLowest, surfaceTintColor: Colors.transparent, iconTheme: IconThemeData(color: t.colorScheme.primary)), body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), child: Column(children: [
      _info(t), const SizedBox(height: 16), _sb(t, ht, at), const SizedBox(height: 12), _details(t, st),
      if (match.homeScorers.isNotEmpty || match.awayScorers.isNotEmpty) ...[const SizedBox(height: 12), _goals(t)],
      const SizedBox(height: 32),
    ])));
  }

  Widget _info(ThemeData t) => Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(12)), child: Text(match.roundDisplay, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: t.colorScheme.onSurfaceVariant, letterSpacing: 1)));

  Widget _sb(ThemeData t, TeamE? ht, TeamE? at) => Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: match.isLive ? t.colorScheme.primary : t.colorScheme.outlineVariant)), child: Row(children: [
    Expanded(child: _tc(match.home, match.homeAbbr, ht?.flag, t)),
    SizedBox(width: 100, child: Column(children: [Text(match.scoreDisplay, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -2)), const SizedBox(height: 6), Text(match.statusDisplay, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: match.isLive ? t.colorScheme.error : t.colorScheme.onSurfaceVariant))])),
    Expanded(child: _tc(match.away, match.awayAbbr, at?.flag, t)),
  ]));

  Widget _tc(String n, String a, String? flag, ThemeData t) => Column(children: [Container(width: 64, height: 64, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: t.colorScheme.outlineVariant), color: Colors.white), clipBehavior: Clip.antiAlias, child: flag != null ? Padding(padding: const EdgeInsets.all(4), child: Image.network(flag, errorBuilder: (c, o, s) => Center(child: Text(a, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.colorScheme.onSurfaceVariant))))) : Center(child: Text(a, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.colorScheme.onSurfaceVariant)))), const SizedBox(height: 8), Text(n, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis)]);

  Widget _details(ThemeData t, StadiumE? st) => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.colorScheme.outlineVariant)), child: Column(children: [
    _ti(Icons.calendar_today_outlined, 'Fecha', DateFormat('EEEE, d MMMM yyyy', 'es').format(match.date), t),
    _ti(Icons.schedule_outlined, 'Hora', match.timeDisplay, t),
    _ti(Icons.emoji_events_outlined, 'Fase', match.roundDisplay, t),
    if (st != null) _ti(Icons.stadium_outlined, 'Estadio', '${st.name}, ${st.city}', t),
  ]));

  Widget _goals(ThemeData t) => Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.colorScheme.outlineVariant)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Icon(Icons.sports_soccer, size: 20, color: const Color(0xFF2E7D32)), const SizedBox(width: 8), Text('Goles', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: t.colorScheme.onSurface))]),
    const SizedBox(height: 12),
    if (match.homeScorers.isNotEmpty) ...[Text(match.home, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.colorScheme.onSurfaceVariant)), const SizedBox(height: 8), ...match.homeScorers.map((s) => _gr(s, t))],
    if (match.awayScorers.isNotEmpty) ...[const SizedBox(height: 12), Text(match.away, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.colorScheme.onSurfaceVariant)), const SizedBox(height: 8), ...match.awayScorers.map((s) => _gr(s, t))],
  ]));

  Widget _gr(ScorerE s, ThemeData t) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(children: [SizedBox(width: 36, child: Text(s.minute, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.colorScheme.onSurfaceVariant))), Icon(Icons.sports_soccer, size: 14, color: const Color(0xFF2E7D32)), const SizedBox(width: 8), Expanded(child: Text(s.player, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)))]));

  Widget _ti(IconData ic, String l, String v, ThemeData t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 18, child: Icon(ic, size: 18, color: t.colorScheme.onSurfaceVariant)),
      const SizedBox(width: 16),
      SizedBox(width: 80, child: Text(l, style: TextStyle(fontSize: 14, color: t.colorScheme.onSurfaceVariant))),
      Expanded(child: Text(v, textAlign: TextAlign.right, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: t.colorScheme.onSurface), maxLines: 2, overflow: TextOverflow.ellipsis)),
    ]),
  );
}
