import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:table_calendar/table_calendar.dart';

class DynamicCalendarCard extends StatefulWidget {
  final DateTime initialSelectedDay;
  final ValueChanged<DateTime>? onDayChanged;

  const DynamicCalendarCard({
    super.key,
    required this.initialSelectedDay,
    this.onDayChanged,
  });

  @override
  State<DynamicCalendarCard> createState() => _DynamicCalendarCardState();
}

class _DynamicCalendarCardState extends State<DynamicCalendarCard> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    _focusedDay = widget.initialSelectedDay;
    _selectedDay = widget.initialSelectedDay;
  }

  bool get isMonthView => _calendarFormat == CalendarFormat.month;

  String get formattedMonthYear =>
      DateFormat('MMMM yyyy', 'id_ID').format(_focusedDay);

  String get formattedSelectedDay =>
      DateFormat('EEE, d MMM', 'id_ID').format(_selectedDay);

  void _toggleCalendarFormat() {
    setState(() {
      _calendarFormat = isMonthView
          ? CalendarFormat.week
          : CalendarFormat.month;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.calendar_today_outlined,
                      size: 20,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedMonthYear,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Hari ini • $formattedSelectedDay',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              InkWell(
                onTap: _toggleCalendarFormat,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isMonthView
                        ? AppColors.softBlueBg
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isMonthView ? 'Minggu Ini' : 'Bulan Ini',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isMonthView
                              ? AppColors.primaryBlue
                              : AppColors.textDark,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        isMonthView
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: isMonthView
                            ? AppColors.primaryBlue
                            : AppColors.textDark,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TableCalendar(
            locale: 'id_ID',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2035, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            startingDayOfWeek: StartingDayOfWeek.sunday,
            headerVisible: false,
            availableGestures: AvailableGestures.horizontalSwipe,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              widget.onDayChanged?.call(selectedDay);
            },
            onPageChanged: (focusedDay) {
              setState(() => _focusedDay = focusedDay);
            },
            daysOfWeekStyle: const DaysOfWeekStyle(
              weekdayStyle: TextStyle(fontSize: 12, color: AppColors.textMuted),
              weekendStyle: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(
                color: AppColors.softBlueBg,
                shape: BoxShape.circle,
              ),
              todayTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryBlue,
              ),
              selectedDecoration: const BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
              ),
              selectedTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              defaultTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
              weekendTextStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
