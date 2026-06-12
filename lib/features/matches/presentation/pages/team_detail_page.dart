import 'package:flutter/material.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/domain/entities/team_entity.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';

class TeamDetailPage extends StatefulWidget {
  final int teamId;
  final MatchesRepository repository;

  const TeamDetailPage({super.key, required this.teamId, required this.repository});

  @override
  State<TeamDetailPage> createState() => _TeamDetailPageState();
}

class _TeamDetailPageState extends State<TeamDetailPage> {
  late Future<(TeamEntity?, Failure?)> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.getTeamById(widget.teamId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(title: const Text('Equipo'), backgroundColor: theme.colorScheme.surfaceContainerLowest, surfaceTintColor: Colors.transparent, iconTheme: IconThemeData(color: theme.colorScheme.primary)),
      body: FutureBuilder<(TeamEntity?, Failure?)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return _buildError(UnknownFailure(message: snapshot.error.toString()));
          final result = snapshot.data;
          if (result == null) return _buildError(const UnknownFailure(message: 'Error'));
          final (team, failure) = result;
          if (failure != null) return _buildError(failure);
          if (team == null) return _buildError(const UnknownFailure(message: 'Equipo no encontrado'));
          return _buildContent(team);
        },
      ),
    );
  }

  Widget _buildContent(TeamEntity team) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                Container(
                  width: 88, height: 88,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: theme.colorScheme.outlineVariant), color: Colors.white),
                  clipBehavior: Clip.antiAlias,
                  child: team.crest != null ? Padding(padding: const EdgeInsets.all(8), child: Image.network(team.crest!, fit: BoxFit.contain, errorBuilder: (_, e, s) => Icon(Icons.shield, size: 40, color: theme.colorScheme.onSurfaceVariant))) : Icon(Icons.shield, size: 40, color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                Text(team.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600, letterSpacing: -0.5)),
                if (team.shortName != null) Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(team.shortName!, style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                if (team.founded != null) _tile(Icons.calendar_today_outlined, 'Fundado', team.founded.toString()),
                if (team.clubColors != null) _tile(Icons.palette_outlined, 'Colores', team.clubColors!),
                if (team.venue != null) _tile(Icons.stadium_outlined, 'Estadio', team.venue!),
                if (team.address != null) _tile(Icons.location_on_outlined, 'Dirección', team.address!),
              ],
            ),
          ),
          if (team.coachName != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Entrenador', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 48, height: 48,
                        decoration: BoxDecoration(color: theme.colorScheme.primaryFixed, borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.person, color: theme.colorScheme.onPrimaryFixed, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(team.coachName!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                          if (team.coachNationality != null) Text(team.coachNationality!, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (team.squad.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.group_outlined, size: 18, color: theme.colorScheme.onSurface),
                      const SizedBox(width: 8),
                      Text('Plantilla (${team.squad.length})', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._groupSquad(team, theme),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  List<Widget> _groupSquad(TeamEntity team, ThemeData theme) {
    final order = ['Goalkeeper', 'Defender', 'Midfielder', 'Attacker'];
    final grouped = <String, List<_SR>>{};
    for (final p in team.squad.where((p) => p.name.isNotEmpty)) {
      final pos = p.position ?? 'Otros';
      grouped.putIfAbsent(pos, () => []);
      grouped[pos]!.add(_SR(dorsal: p.shirtNumber, name: p.name, nationality: p.nationality));
    }
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        final ia = order.indexOf(a), ib = order.indexOf(b);
        if (ia != -1 && ib != -1) return ia.compareTo(ib);
        if (ia != -1) return -1;
        if (ib != -1) return 1;
        return a.compareTo(b);
      });

    return sortedKeys.map((pos) {
      final players = grouped[pos]!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(pos, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurface, letterSpacing: 0.5)),
          ),
          ...players.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    SizedBox(width: 24, child: Text(p.dorsal?.toString() ?? '-', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurfaceVariant))),
                    const SizedBox(width: 12),
                    Expanded(child: Text(p.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400))),
                    if (p.nationality != null) Text(p.nationality!, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              )),
        ],
      );
    }).toList();
  }

  Widget _tile(IconData icon, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Text(label, style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant)),
          const Spacer(),
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(Failure failure) {
    String msg;
    switch (failure) {
      case NetworkFailure(): msg = 'Error de red'; break;
      case TimeoutFailure(): msg = 'Tiempo agotado'; break;
      case ApiKeyFailure(): msg = 'API Key invlida'; break;
      case ServerFailure(): msg = 'Error del servidor'; break;
      case UnknownFailure(): msg = failure.message; break;
    }
    return Center(child: Text(msg, style: TextStyle(color: Theme.of(context).colorScheme.error)));
  }
}

class _SR {
  final int? dorsal;
  final String name;
  final String? nationality;
  const _SR({this.dorsal, required this.name, this.nationality});
}
