import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/core/errors/failure.dart';
import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';
import 'package:api_mundial/features/matches/domain/repositories/matches_repository.dart';
import 'package:api_mundial/features/matches/presentation/pages/team_detail_page.dart';

class MatchDetailPage extends StatefulWidget {
  final int matchId;
  final MatchesRepository repository;

  const MatchDetailPage({super.key, required this.matchId, required this.repository});

  @override
  State<MatchDetailPage> createState() => _MatchDetailPageState();
}

class _MatchDetailPageState extends State<MatchDetailPage> {
  late Future<(MatchEntity?, Failure?)> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.repository.getMatchById(widget.matchId);
  }

  void _navigateToTeam(int? teamId) {
    if (teamId == null) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => TeamDetailPage(teamId: teamId, repository: widget.repository)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(title: const Text('Detalle'), backgroundColor: theme.colorScheme.surfaceContainerLowest, surfaceTintColor: Colors.transparent, iconTheme: IconThemeData(color: theme.colorScheme.primary)),
      body: FutureBuilder<(MatchEntity?, Failure?)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return _buildError(UnknownFailure(message: snapshot.error.toString()));
          final result = snapshot.data;
          if (result == null) return _buildError(const UnknownFailure(message: 'Error inesperado'));
          final (match, failure) = result;
          if (failure != null) return _buildError(failure);
          if (match == null) return _buildError(const UnknownFailure(message: 'Partido no encontrado'));
          return _buildContent(match);
        },
      ),
    );
  }

  Widget _buildContent(MatchEntity match) {
    final theme = Theme.of(context);
    final isLive = match.isLive;
    final isFinished = match.hasStarted && !match.isLive;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        children: [
          if (match.group != null || match.venue != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                border: isLive ? Border.all(color: theme.colorScheme.primary) : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (match.group != null) Text(_formatGroup(match.group!).toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1)),
                  if (match.venue != null) Flexible(child: Text(match.venue!, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant), overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: isLive ? theme.colorScheme.primary : theme.colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _TeamColumn(name: match.homeTeam, tla: match.homeTeamTla, logo: match.homeTeamLogo, onTap: () => _navigateToTeam(match.homeTeamId))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        children: [
                          Text(match.scoreDisplay, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700, letterSpacing: -2)),
                          if (isLive)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(8)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(width: 4, height: 4, decoration: const BoxDecoration(color: Color(0xFFBA1A1A), shape: BoxShape.circle)),
                                    const SizedBox(width: 4),
                                    Text(match.statusDisplay, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF93000A))),
                                  ],
                                ),
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(isFinished ? 'FINALIZADO' : DateFormat('HH:mm').format(match.dateTime.toLocal()), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 0.5)),
                            ),
                        ],
                      ),
                    ),
                    Expanded(child: _TeamColumn(name: match.awayTeam, tla: match.awayTeamTla, logo: match.awayTeamLogo, onTap: () => _navigateToTeam(match.awayTeamId))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Column(
              children: [
                _InfoTile(Icons.calendar_today_outlined, 'Fecha', DateFormat('EEEE, d MMMM yyyy', 'es').format(match.dateTime.toLocal())),
                _InfoTile(Icons.schedule_outlined, 'Hora local', DateFormat('HH:mm').format(match.dateTime.toLocal())),
                if (match.venue != null) _InfoTile(Icons.stadium_outlined, 'Estadio', match.venue!),
                if (match.stage != null) _InfoTile(Icons.emoji_events_outlined, 'Fase', _formatGroup(match.stage!)),
              ],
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
      case ServerFailure(): msg = 'Error del servidor (${failure.statusCode ?? "N/A"})'; break;
      case UnknownFailure(): msg = failure.message; break;
    }
    return Center(child: Text(msg, style: TextStyle(color: Theme.of(context).colorScheme.error)));
  }

  String _formatGroup(String text) {
    if (text.startsWith('GROUP_')) return 'Grupo ${text.substring(6).replaceAll('_', ' ')}';
    return text.replaceAll('_', ' ');
  }
}

class _TeamColumn extends StatelessWidget {
  final String name;
  final String? tla;
  final String? logo;
  final VoidCallback onTap;

  const _TeamColumn({required this.name, this.tla, this.logo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: theme.colorScheme.outlineVariant), color: Colors.white),
            clipBehavior: Clip.antiAlias,
            child: logo != null ? Padding(padding: const EdgeInsets.all(2), child: Image.network(logo!, fit: BoxFit.cover, errorBuilder: (_, e, s) => Icon(Icons.shield, size: 28, color: theme.colorScheme.onSurfaceVariant))) : Icon(Icons.shield, size: 28, color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis),
          if (tla != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(tla!, textAlign: TextAlign.center, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 0.5)),
            ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 16),
          Text(label, style: TextStyle(fontSize: 14, color: theme.colorScheme.onSurfaceVariant)),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurface)),
        ],
      ),
    );
  }
}
