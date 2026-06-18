import 'package:flutter/material.dart';
import 'package:api_mundial/features/matches/domain/entities/entities.dart';

class MatchCard extends StatelessWidget {
  final MatchE match; final VoidCallback? onTap;
  const MatchCard({super.key, required this.match, this.onTap});

  @override Widget build(BuildContext c) {
    final t = Theme.of(c); final l = match.isLive, f = match.isFinished;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: f ? t.colorScheme.surfaceContainerLow : t.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: l ? t.colorScheme.error.withAlpha(80) : t.colorScheme.outlineVariant.withAlpha(120), width: l ? 1.5 : 1),
          boxShadow: !f ? [BoxShadow(color: t.colorScheme.shadow.withAlpha(20), blurRadius: 4, offset: const Offset(0, 1))] : null,
        ),
        child: Row(children: [
          Expanded(child: Column(children: [
            _teamRow(t, match.home, match.homeAbbr, match.homeFlag, true),
            const SizedBox(height: 10),
            _teamRow(t, match.away, match.awayAbbr, match.awayFlag, false),
          ])),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(color: l ? t.colorScheme.errorContainer : t.colorScheme.surfaceContainerLow, borderRadius: BorderRadius.circular(10)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text((l || f) ? match.scoreDisplay : match.timeDisplay, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: l ? t.colorScheme.error : t.colorScheme.onSurface, letterSpacing: -0.5)),
              const SizedBox(height: 3),
              Text(l ? 'LIVE' : f ? 'FT' : match.group, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: l ? t.colorScheme.error : t.colorScheme.onSurfaceVariant, letterSpacing: 1)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _teamRow(ThemeData t, String name, String tla, String? flag, bool isFirst) => Row(children: [
    Container(width: 24, height: 24, decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), border: Border.all(color: t.colorScheme.outlineVariant.withAlpha(100))), clipBehavior: Clip.antiAlias, child: flag != null ? Image.network(flag, fit: BoxFit.cover, errorBuilder: (c, o, s) => _abbr(t, tla)) : _abbr(t, tla)),
    const SizedBox(width: 10),
    Expanded(child: Text(name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.colorScheme.onSurface, height: 1.2), overflow: TextOverflow.ellipsis)),
    if (tla.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 4), child: Text(tla, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: t.colorScheme.onSurfaceVariant, letterSpacing: 0.5))),
  ]);

  Widget _abbr(ThemeData t, String a) => Center(child: Text(a.length > 3 ? a.substring(0, 3) : a, style: TextStyle(fontSize: 7, fontWeight: FontWeight.w800, color: t.colorScheme.onSurfaceVariant)));
}
