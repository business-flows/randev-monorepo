import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

/// Fully functional Calendar Widget with week and day views
class CalendarWidget extends StatefulWidget {
  final DateTime selectedDate;
  final CalendarView view;
  final Function(DateTime) onDateSelected;
  final Function(DateTime)? onWeekChanged;
  final Map<DateTime, List<CalendarEvent>>? events;
  final List<String>? staffColumns;
  final Widget Function(CalendarEvent)? eventBuilder;
  final VoidCallback? onSlotLongPress;
  final double timeSlotHeight;

  const CalendarWidget({
    super.key,
    required this.selectedDate,
    this.view = CalendarView.week,
    required this.onDateSelected,
    this.onWeekChanged,
    this.events,
    this.staffColumns,
    this.eventBuilder,
    this.onSlotLongPress,
    this.timeSlotHeight = 60,
  });

  @override
  State<CalendarWidget> createState() => _CalendarWidgetState();
}

class _CalendarWidgetState extends State<CalendarWidget> {
  late DateTime _selectedDate;
  late DateTime _currentWeekStart;
  final Set<DateTime> _expandedDays = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.selectedDate;
    _currentWeekStart = _weekStart(_selectedDate);
  }

  @override
  void didUpdateWidget(CalendarWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate) {
      _selectedDate = widget.selectedDate;
      _currentWeekStart = _weekStart(_selectedDate);
    }
  }

  DateTime _weekStart(DateTime date) {
    final daysSinceMonday = date.weekday - DateTime.monday;
    return DateTime(date.year, date.month, date.day - daysSinceMonday);
  }

  void _goToPreviousWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.subtract(const Duration(days: 7));
    });
    widget.onWeekChanged?.call(_currentWeekStart);
  }

  void _goToNextWeek() {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(const Duration(days: 7));
    });
    widget.onWeekChanged?.call(_currentWeekStart);
  }

  void _goToToday() {
    setState(() {
      _selectedDate = DateTime.now();
      _currentWeekStart = _weekStart(_selectedDate);
    });
    widget.onDateSelected(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildHeader(),
        const SizedBox(height: 8),
        _buildWeekStrip(),
        const SizedBox(height: 8),
        const Divider(),
        Expanded(
          child: widget.view == CalendarView.week
              ? _buildWeekView()
              : _buildDayView(),
        ),
      ],
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          IconButton(
            onPressed: _goToPreviousWeek,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: GestureDetector(
              onTap: _goToToday,
              child: Text(
                DateFormat('MMMM yyyy').format(_currentWeekStart),
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          IconButton(
            onPressed: _goToNextWeek,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  Widget _buildWeekStrip() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(7, (index) {
          final date = _currentWeekStart.add(Duration(days: index));
          final isSelected = date.year == _selectedDate.year &&
              date.month == _selectedDate.month &&
              date.day == _selectedDate.day;
          final isToday = _isToday(date);
          final eventCount = widget.events?[DateTime(date.year, date.month, date.day)]?.length ?? 0;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedDate = date);
                widget.onDateSelected(date);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).colorScheme.primary : null,
                  borderRadius: BorderRadius.circular(12),
                  border: isToday && !isSelected
                      ? Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 1.5,
                        )
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      DateFormat('EEE').format(date),
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: isSelected
                            ? Colors.white70
                            : Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${date.day}',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.grey.shade800,
                      ),
                    ),
                    if (eventCount > 0) ...[
                      const SizedBox(height: 2),
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white70
                              : Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: 7),
                    ],
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWeekView() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 7,
      itemBuilder: (context, index) {
        final date = _currentWeekStart.add(Duration(days: index));
        final dayEvents = widget.events?[DateTime(date.year, date.month, date.day)] ?? [];
        final isExpanded = _expandedDays.contains(date);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedDays.remove(date);
                  } else {
                    _expandedDays.add(date);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: _isToday(date)
                            ? Theme.of(context).colorScheme.primary
                            : Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${date.day}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _isToday(date)
                                ? Colors.white
                                : Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE').format(date),
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (dayEvents.isNotEmpty)
                            Text(
                              '${dayEvents.length} booking${dayEvents.length > 1 ? 's' : ''}',
                              style: GoogleFonts.poppins(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
            ),
            if (isExpanded || dayEvents.isNotEmpty && !isExpanded)
              ...dayEvents.map((event) => _buildEventCard(event)),
            const Divider(),
          ],
        );
      },
    );
  }

  Widget _buildDayView() {
    final dayEvents = widget.events?[DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
        )] ??
        [];

    final hasStaffColumns = widget.staffColumns != null && widget.staffColumns!.isNotEmpty;

    if (hasStaffColumns) {
      return _buildStaffColumnDayView(dayEvents);
    }

    return _buildTimeSlotDayView(dayEvents);
  }

  Widget _buildStaffColumnDayView(List<CalendarEvent> events) {
    return Column(
      children: [
        // Staff header
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: Text(
                  'Time',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
              ...widget.staffColumns!.map((staff) => Expanded(
                    child: Center(
                      child: Text(
                        staff,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )),
            ],
          ),
        ),
        const Divider(),
        // Time grid
        Expanded(
          child: ListView.builder(
            itemCount: 24,
            itemBuilder: (context, hour) {
              final timeStr = '${hour.toString().padLeft(2, '0')}:00';
              return Container(
                height: widget.timeSlotHeight,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade100),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: Text(
                        timeStr,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    ...widget.staffColumns!.map((_) => Expanded(
                          child: GestureDetector(
                            onLongPress: widget.onSlotLongPress,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: Colors.grey.shade100),
                                ),
                              ),
                            ),
                          ),
                        )),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTimeSlotDayView(List<CalendarEvent> events) {
    return ListView.builder(
      itemCount: 24,
      itemBuilder: (context, hour) {
        final timeStr = '${hour.toString().padLeft(2, '0')}:00';
        final hourEvents = events.where((e) {
          final eventHour = int.parse(e.startTime.split(':')[0]);
          return eventHour == hour;
        }).toList();

        return Container(
          height: widget.timeSlotHeight,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 60,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    timeStr,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onLongPress: widget.onSlotLongPress,
                  child: hourEvents.isNotEmpty
                      ? Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: hourEvents.map((e) => _buildEventChip(e)).toList(),
                        )
                      : Container(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEventCard(CalendarEvent event) {
    if (widget.eventBuilder != null) {
      return widget.eventBuilder!(event);
    }

    return Container(
      margin: const EdgeInsets.only(left: 52, bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: event.color?.withOpacity(0.1) ?? Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: event.color?.withOpacity(0.3) ?? Colors.blue.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: event.color ?? Colors.blue,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  event.title,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${event.startTime} - ${event.endTime}',
                style: GoogleFonts.poppins(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          if (event.subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              event.subtitle!,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventChip(CalendarEvent event) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: event.color?.withOpacity(0.15) ?? Colors.blue.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        event.title,
        style: GoogleFonts.poppins(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: event.color ?? Colors.blue,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }
}

// ─── Calendar View Enum ─────────────────────────────────────────────

enum CalendarView { week, day }

// ─── Calendar Event ─────────────────────────────────────────────────

class CalendarEvent {
  final String id;
  final String title;
  final String? subtitle;
  final String startTime;
  final String endTime;
  final Color? color;
  final Map<String, dynamic>? data;

  CalendarEvent({
    required this.id,
    required this.title,
    this.subtitle,
    required this.startTime,
    required this.endTime,
    this.color,
    this.data,
  });
}
