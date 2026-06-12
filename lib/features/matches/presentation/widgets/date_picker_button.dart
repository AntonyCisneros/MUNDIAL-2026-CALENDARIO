import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:api_mundial/core/config/api_config.dart';

class DatePickerButton extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;

  const DatePickerButton({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isToday = _isSameDay(selectedDate, DateTime.now());
    final label = isToday ? 'Hoy' : DateFormat('EEE, d MMM', 'es').format(selectedDate);

    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _openDatePicker(context),
          child: Container(
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.calendar_today_outlined, size: 15, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: theme.colorScheme.primary),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.expand_more, size: 18, color: theme.colorScheme.primary.withValues(alpha: 0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDatePicker(BuildContext context) async {
    final initialDate = selectedDate.isAfter(ApiConfig.tournamentEnd)
        ? ApiConfig.tournamentEnd
        : selectedDate.isBefore(ApiConfig.tournamentStart)
            ? ApiConfig.tournamentStart
            : selectedDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: ApiConfig.tournamentStart,
      lastDate: ApiConfig.tournamentEnd,
      helpText: 'Selecciona una fecha',
      cancelText: 'Cancelar',
      confirmText: 'Ver partidos',
      fieldLabelText: 'Fecha',
      fieldHintText: 'dd/mm/aaaa',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            dialogTheme: DialogThemeData(backgroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && !_isSameDay(picked, selectedDate)) {
      onDateSelected(picked);
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
