import 'package:flutter/material.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';

class TeamDetailPage extends StatelessWidget {
  final SquadE squad; final String? flag; const TeamDetailPage({super.key, required this.squad, this.flag});

  @override Widget build(BuildContext c) {
    final t = Theme.of(c);
    return Scaffold(backgroundColor: t.colorScheme.surfaceContainerLowest, appBar: AppBar(title: Text(squad.name), backgroundColor: t.colorScheme.surfaceContainerLowest, surfaceTintColor: Colors.transparent, iconTheme: IconThemeData(color: t.colorScheme.primary)), body: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(children: [
      Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.colorScheme.outlineVariant)), child: Column(children: [
        if (flag != null) Image.network(flag!, width: 80, height: 53, fit: BoxFit.cover, errorBuilder: (c, o, s) => Icon(Icons.shield, size: 48, color: t.colorScheme.onSurfaceVariant)) else Icon(Icons.shield, size: 48, color: t.colorScheme.onSurfaceVariant),
        const SizedBox(height: 12), Text(squad.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600)),
        if (squad.coach.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text('DT: ${squad.coach}', style: TextStyle(fontSize: 14, color: t.colorScheme.onSurfaceVariant))),
      ])),
      if (squad.players.isNotEmpty) ...[const SizedBox(height: 12), _squadCard(t)],
      const SizedBox(height: 32),
    ])));
  }

  Widget _squadCard(ThemeData t) {
    final order = ['Goalkeeper', 'Defence', 'Midfield', 'Offence'];
    final grouped = <String, List<SquadPlayer>>{};
    for (final p in squad.players) { grouped.putIfAbsent(p.position, () => []); grouped[p.position]!.add(p); }
    final keys = grouped.keys.toList()..sort((a, b) { final ia = order.indexOf(a), ib = order.indexOf(b); if (ia != -1 && ib != -1) return ia.compareTo(ib); if (ia != -1) return -1; if (ib != -1) return 1; return a.compareTo(b); });

    return Container(width: double.infinity, padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: t.colorScheme.surfaceContainerLowest, borderRadius: BorderRadius.circular(12), border: Border.all(color: t.colorScheme.outlineVariant)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(Icons.group_outlined, size: 18, color: t.colorScheme.onSurface), const SizedBox(width: 8), Text('Plantilla (${squad.players.length})', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.colorScheme.onSurface))]),
      const SizedBox(height: 12),
      ...keys.map((pos) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(_pos(pos), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.colorScheme.onSurface, letterSpacing: 0.5))),
        ...grouped[pos]!.map((p) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Row(children: [Expanded(child: Text(p.name, style: const TextStyle(fontSize: 14))), if (p.nationality.isNotEmpty) Text(p.nationality, style: TextStyle(fontSize: 11, color: t.colorScheme.onSurfaceVariant))]))),
      ])),
    ]));
  }

  String _pos(String p) { switch(p) { case 'Goalkeeper': return 'Porteros'; case 'Defence': return 'Defensas'; case 'Midfield': return 'Mediocampistas'; case 'Offence': return 'Delanteros'; default: return p; } }
}
