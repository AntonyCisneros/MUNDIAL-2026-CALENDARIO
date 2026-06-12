import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/core/config/api_config.dart';

class DateStrip extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const DateStrip({super.key, required this.selectedDate, required this.onDateSelected});

  @override
  State<DateStrip> createState() => _DateStripState();
}

class _DateStripState extends State<DateStrip> {
  final ScrollController _scrollController = ScrollController();
  late final List<DateTime> _dates;

  @override
  void initState() {
    super.initState();
    _dates = _buildAllTournamentDates();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void didUpdateWidget(DateStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isSameDay(oldWidget.selectedDate, widget.selectedDate)) {
      _scrollToSelected();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<DateTime> _buildAllTournamentDates() {
    final dates = <DateTime>[];
    for (var d = ApiConfig.tournamentStart;
        !d.isAfter(ApiConfig.tournamentEnd);
        d = d.add(const Duration(days: 1))) {
      dates.add(d);
    }
    return dates;
  }

  void _scrollToSelected() {
    if (!_scrollController.hasClients) return;
    final index = _dates.indexWhere((d) => _isSameDay(d, widget.selectedDate));
    if (index < 0) return;
    final itemWidth = 72.0 + 16.0;
    final offset = (index * itemWidth) - (MediaQuery.of(context).size.width / 2) + (itemWidth / 2);
    final maxScroll = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      offset.clamp(0.0, maxScroll),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 80,
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: _dates.length,
        itemBuilder: (context, index) {
          final date = _dates[index];
          final selected = _isSameDay(date, widget.selectedDate);

          return Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: () => widget.onDateSelected(date),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 72,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: selected ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                  ),
                  boxShadow: selected
                      ? [BoxShadow(color: theme.colorScheme.primary.withValues(alpha: 0.15), blurRadius: 4, offset: const Offset(0, 2))]
                      : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('MMM', 'es').format(date).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: selected ? theme.colorScheme.onPrimary.withValues(alpha: 0.9) : theme.colorScheme.onSurfaceVariant,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date.day.toString(),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w500,
                        color: selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
