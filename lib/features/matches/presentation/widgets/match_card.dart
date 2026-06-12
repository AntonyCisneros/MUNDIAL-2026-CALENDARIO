import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/features/matches/domain/entities/match_entity.dart';

class MatchCard extends StatelessWidget {
  final MatchEntity match;
  final VoidCallback onTap;

  const MatchCard({super.key, required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLive = match.isLive;
    final isFinished = match.hasStarted && !match.isLive;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isFinished ? theme.colorScheme.surfaceContainerLow : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isLive ? theme.colorScheme.primary : theme.colorScheme.outlineVariant),
      ),
      child: Opacity(
        opacity: isFinished ? 0.8 : 1.0,
        child: Column(
          children: [
            if (isLive) _buildLiveHeader(context),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(flex: 5, child: _buildTeamsColumn(context, isFinished)),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border(left: BorderSide(color: theme.colorScheme.outlineVariant)),
                    ),
                    child: _buildScoreColumn(context, isLive, isFinished),
                  ),
                  _buildActionButton(theme, isFinished),
                ],
              ),
            ),
            if (!isLive)
              InkWell(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(12), bottomRight: Radius.circular(12)),
                onTap: onTap,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
                  ),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Ver detalles', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: theme.colorScheme.primary, letterSpacing: 1)),
                        const SizedBox(width: 4),
                        Icon(Icons.chevron_right, size: 16, color: theme.colorScheme.primary),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiveHeader(BuildContext context) {
    final theme = Theme.of(context);
    final groupText = match.group ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(11), topRight: Radius.circular(11)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Grupo $groupText', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1)),
          if (match.venue != null)
            Flexible(child: Text(match.venue!, style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurfaceVariant), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _buildTeamsColumn(BuildContext context, bool isFinished) {
    return Column(
      children: [
        _teamRow(context, match.homeTeam, match.homeTeamTla, match.homeTeamLogo, isFinished),
        const SizedBox(height: 12),
        _teamRow(context, match.awayTeam, match.awayTeamTla, match.awayTeamLogo, isFinished),
      ],
    );
  }

  Widget _teamRow(BuildContext context, String name, String? tla, String? logo, bool finished) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: ColorFiltered(
            colorFilter: finished ? const ColorFilter.matrix(<double>[
              0.33, 0.59, 0.11, 0, 0,
              0.33, 0.59, 0.11, 0, 0,
              0.33, 0.59, 0.11, 0, 0,
              0, 0, 0, 1, 0,
            ]) : const ColorFilter.mode(Colors.transparent, BlendMode.multiply),
            child: logo != null
                ? Image.network(logo, fit: BoxFit.cover, errorBuilder: (_, e, s) => _fallbackIcon(theme))
                : _fallbackIcon(theme),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.3),
                overflow: TextOverflow.ellipsis,
              ),
              if (tla != null)
                Text(
                  tla,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Theme.of(context).colorScheme.onSurfaceVariant, letterSpacing: 0.5),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScoreColumn(BuildContext context, bool isLive, bool isFinished) {
    final theme = Theme.of(context);
    final time = DateFormat('HH:mm').format(match.dateTime.toLocal());
    final group = match.group;

    String subtitle;
    if (isLive) {
      subtitle = '${match.statusDisplay}  $time';
    } else if (isFinished) {
      subtitle = 'FINALIZADO';
    } else if (group != null) {
      subtitle = _formatGroup(group).toUpperCase();
    } else {
      subtitle = '';
    }

    return SizedBox(
      width: 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            (isLive || isFinished) ? match.scoreDisplay : time,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500, color: isLive ? theme.colorScheme.primary : theme.colorScheme.onSurface, letterSpacing: -1),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: theme.colorScheme.onSurfaceVariant, letterSpacing: 1),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(ThemeData theme, bool isFinished) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isFinished ? Colors.transparent : theme.colorScheme.primaryFixed,
          borderRadius: BorderRadius.circular(20),
          border: isFinished ? Border.all(color: theme.colorScheme.outlineVariant) : null,
        ),
        child: Icon(
          isFinished ? Icons.analytics_outlined : Icons.notifications_outlined,
          size: 20,
          color: isFinished ? theme.colorScheme.primary : theme.colorScheme.onPrimaryFixed,
        ),
      ),
    );
  }

  Widget _fallbackIcon(ThemeData theme) {
    return Icon(Icons.shield, size: 14, color: theme.colorScheme.onSurfaceVariant);
  }

  String _formatGroup(String group) {
    if (group.startsWith('GROUP_')) return 'Grupo ${group.substring(6).replaceAll('_', ' ')}';
    return group.replaceAll('_', ' ');
  }
}
