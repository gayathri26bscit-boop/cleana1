import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// Interactive monthly calendar highlighting dates with upcoming cleanup campaigns.
class MonthCalendarCard extends StatelessWidget {
  const MonthCalendarCard({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.eventCountsByDay,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onSelectDate,
  });

  final DateTime focusedMonth;
  final DateTime? selectedDate;
  final Map<DateTime, int> eventCountsByDay;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<DateTime> onSelectDate;

  static const _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekdays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

    final firstOfMonth = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final leadingBlanks = firstOfMonth.weekday % 7; // Sunday = 0
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;
    final today = DateTime.now();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          children: [
            // Month navigation header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: onPreviousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Text(
                  '${_monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: onNextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Weekday labels
            Row(
              children: _weekdays
                  .map(
                    (day) => Expanded(
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: secondary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            // Calendar grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 4,
                childAspectRatio: 1.0,
              ),
              itemBuilder: (context, index) {
                final dayNumber = index - leadingBlanks + 1;
                if (dayNumber < 1 || dayNumber > daysInMonth) {
                  return const SizedBox.shrink();
                }

                final date =
                    DateTime(focusedMonth.year, focusedMonth.month, dayNumber);
                final key = DateTime(date.year, date.month, date.day);
                final eventCount = eventCountsByDay[key] ?? 0;
                final isSelected =
                    selectedDate != null && _isSameDay(date, selectedDate!);
                final isToday = _isSameDay(date, today);

                Color? bg;
                if (isSelected) {
                  bg = AppColors.primary;
                } else if (eventCount > 0) {
                  bg = isDark ? const Color(0xFF1A3A28) : AppColors.mintTint;
                }

                final textColor = isSelected
                    ? AppColors.white
                    : (eventCount > 0
                        ? (isDark
                            ? AppColors.brightLeaf
                            : AppColors.primaryDark)
                        : (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.textPrimary));

                return Material(
                  color: bg ?? Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: isToday && !isSelected
                        ? const BorderSide(color: AppColors.emerald, width: 1.4)
                        : BorderSide.none,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelectDate(date),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: (eventCount > 0 || isSelected)
                                ? FontWeight.w800
                                : FontWeight.w500,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 3),
                        if (eventCount > 0)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              eventCount > 3 ? 3 : eventCount,
                              (dot) => Container(
                                width: 5,
                                height: 5,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.white
                                      : AppColors.emerald,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox(height: 5),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            // Legend row
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircleAvatar(
                  radius: 4,
                  backgroundColor: AppColors.emerald,
                ),
                const SizedBox(width: 6),
                Text(
                  'Cleanup drive scheduled',
                  style: TextStyle(fontSize: 12, color: secondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
