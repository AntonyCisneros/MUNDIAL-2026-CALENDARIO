import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/core/config/api_config.dart';

class DateStrip extends StatefulWidget {
  final DateTime selectedDate; final ValueChanged<DateTime> onDateSelected;
  const DateStrip({super.key, required this.selectedDate, required this.onDateSelected});
  @override State<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<DateStrip> {
  final ScrollController _sc = ScrollController(); late final List<DateTime> _dates;

  @override void initState() { super.initState(); _dates = _build(); WidgetsBinding.instance.addPostFrameCallback((_) => _scroll()); }
  @override void didUpdateWidget(DateStrip o) { super.didUpdateWidget(o); if (!_same(o.selectedDate, widget.selectedDate)) _scroll(); }
  @override void dispose() { _sc.dispose(); super.dispose(); }

  List<DateTime> _build() { final d = <DateTime>[]; for (var x = ApiConfig.start; !x.isAfter(ApiConfig.end); x = x.add(const Duration(days: 1))) { d.add(x); } return d; }
  void _scroll() { if (!_sc.hasClients) return; final i = _dates.indexWhere((d) => _same(d, widget.selectedDate)); if (i < 0) return; final w = 68.0; final off = (i * w) - (MediaQuery.of(context).size.width / 2) + (w / 2); _sc.animateTo(off.clamp(0.0, _sc.position.maxScrollExtent), duration: const Duration(milliseconds: 300), curve: Curves.easeOut); }
  bool _same(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override Widget build(BuildContext c) {
    final t = Theme.of(c);
    final today = DateTime.now();
    return SizedBox(height: 72, child: ListView.builder(controller: _sc, scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: _dates.length, itemBuilder: (_, i) {
      final d = _dates[i]; final sel = _same(d, widget.selectedDate); final isToday = _same(d, DateTime(today.year, today.month, today.day));
      return Padding(padding: const EdgeInsets.only(right: 8), child: GestureDetector(
        onTap: () => widget.onDateSelected(d),
        child: AnimatedContainer(duration: const Duration(milliseconds: 200), width: 60, padding: const EdgeInsets.symmetric(vertical: 10), decoration: BoxDecoration(
          color: sel ? t.colorScheme.primary : t.colorScheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sel ? t.colorScheme.primary : isToday ? t.colorScheme.primary.withAlpha(80) : t.colorScheme.outlineVariant.withAlpha(100), width: isToday && !sel ? 1.5 : 1),
          boxShadow: sel ? [BoxShadow(color: t.colorScheme.primary.withAlpha(30), blurRadius: 6, offset: const Offset(0, 2))] : null,
        ), child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(DateFormat('MMM', 'es').format(d).toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: sel ? t.colorScheme.onPrimary : t.colorScheme.onSurfaceVariant, letterSpacing: 0.5)),
          const SizedBox(height: 2),
          Text('${d.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: sel ? t.colorScheme.onPrimary : t.colorScheme.onSurface, height: 1.2)),
        ])),
      ));
    }));
  }
}
