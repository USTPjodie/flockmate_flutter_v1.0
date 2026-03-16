import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/page_header.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  Map<DateTime, List<CycleEvent>> _events = {};
  bool _showList = false;

  @override
  void initState() {
    super.initState();
    _generateSampleEvents();
  }

  void _generateSampleEvents() {
    final now = DateTime.now();
    final map = <DateTime, List<CycleEvent>>{};

    void addEvent(int dayOffset, String title, String type) {
      final date = DateTime(now.year, now.month, now.day)
          .add(Duration(days: dayOffset));
      final key = DateTime(date.year, date.month, date.day);
      map.putIfAbsent(key, () => []).add(CycleEvent(
        id: '$dayOffset-$type',
        cycleName: 'Farm A - Cycle',
        cycleId: '1',
        title: title,
        date: date,
        type: type,
        status: dayOffset < 0 ? 'completed' : 'upcoming',
        dayInCycle: 10 + dayOffset,
      ));
    }

    addEvent(-5, 'Vaccination Schedule', 'vaccination');
    addEvent(-2, 'Weight Check', 'weighing');
    addEvent(0, 'Daily Inspection', 'inspection');
    addEvent(3, 'Vaccination Booster', 'vaccination');
    addEvent(7, 'Weight Assessment', 'weighing');
    addEvent(12, 'Health Inspection', 'inspection');
    addEvent(18, 'Pre-Harvest Check', 'inspection');
    addEvent(21, 'Harvest Day', 'harvest');

    setState(() => _events = map);
  }

  List<CycleEvent> _getEventsForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _events[key] ?? [];
  }

  Color _eventColor(String type) {
    switch (type) {
      case 'vaccination': return AppTheme.success;
      case 'weighing': return AppTheme.warning;
      case 'harvest': return AppTheme.accent;
      default: return AppTheme.info;
    }
  }

  IconData _eventIcon(String type) {
    switch (type) {
      case 'vaccination': return Icons.vaccines_rounded;
      case 'weighing': return Icons.scale_rounded;
      case 'harvest': return Icons.agriculture_rounded;
      default: return Icons.search_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents = _getEventsForDay(_selectedDay);
    final upcoming = _events.entries
        .where((e) => e.key.isAfter(DateTime.now().subtract(const Duration(days: 1))))
        .expand((e) => e.value)
        .take(5)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Calendar & Reminders',
              subtitle: 'Track cycle activities',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                child: Builder(builder: (context) {
                  final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
                  final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
                  return Column(
                  children: [
                    // Toggle
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        children: [
                          Expanded(child: _ModeBtn(label: 'Calendar', active: !_showList, onTap: () => setState(() => _showList = false))),
                          Expanded(child: _ModeBtn(label: 'List View', active: _showList, onTap: () => setState(() => _showList = true))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (!_showList) ...[
                      // Calendar
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        color: cardColor,
                        elevation: 2,
                        child: TableCalendar<CycleEvent>(
                          firstDay: DateTime.utc(2020, 1, 1),
                          lastDay: DateTime.utc(2030, 12, 31),
                          focusedDay: _focusedDay,
                          selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
                          eventLoader: _getEventsForDay,
                          onDaySelected: (selected, focused) =>
                              setState(() {
                                _selectedDay = selected;
                                _focusedDay = focused;
                              }),
                          calendarStyle: CalendarStyle(
                            todayDecoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.3),
                              shape: BoxShape.circle,
                            ),
                            selectedDecoration: const BoxDecoration(
                              color: AppTheme.primary,
                              shape: BoxShape.circle,
                            ),
                            todayTextStyle: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                            selectedTextStyle: const TextStyle(color: Colors.white),
                            markerDecoration: const BoxDecoration(color: AppTheme.accent, shape: BoxShape.circle),
                            outsideDaysVisible: false,
                          ),
                          headerStyle: const HeaderStyle(
                            formatButtonVisible: false,
                            titleCentered: true,
                            titleTextStyle: TextStyle(fontFamily: AppTheme.fontName, fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.nearlyBlack),
                          ),
                          daysOfWeekStyle: const DaysOfWeekStyle(
                            weekdayStyle: TextStyle(fontFamily: AppTheme.fontName, fontSize: 12, color: AppTheme.gray),
                            weekendStyle: TextStyle(fontFamily: AppTheme.fontName, fontSize: 12, color: AppTheme.primary),
                          ),
                        ),
                      ),
                      // Legend
                      const SizedBox(height: 12),
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        color: cardColor,
                        elevation: 1,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _Legend(color: AppTheme.success, label: 'Vaccination'),
                              _Legend(color: AppTheme.warning, label: 'Weighing'),
                              _Legend(color: AppTheme.info, label: 'Inspection'),
                              _Legend(color: AppTheme.accent, label: 'Harvest'),
                            ],
                          ),
                        ),
                      ),
                      // Selected day events
                      if (selectedEvents.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _SectionTitle('Events on ${_selectedDay.day}/${_selectedDay.month}/${_selectedDay.year}'),
                        ...selectedEvents.map((e) => _EventCard(event: e, color: _eventColor(e.type), icon: _eventIcon(e.type))),
                      ],
                    ] else ...[
                      // Upcoming reminders
                      _SectionTitle('Upcoming Reminders'),
                      ...upcoming.map((e) => _EventCard(event: e, color: _eventColor(e.type), icon: _eventIcon(e.type))),
                    ],
                  ],
                );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? AppTheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: active ? AppTheme.white : AppTheme.gray)),
        ),
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontFamily: AppTheme.fontName, fontSize: 11, color: AppTheme.gray)),
        ],
      );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(text, style: TextStyle(
            fontFamily: AppTheme.fontName,
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: isDark ? AppTheme.darkText : AppTheme.nearlyBlack)),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final CycleEvent event;
  final Color color;
  final IconData icon;
  const _EventCard({required this.event, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    return Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        color: cardColor,
        elevation: 1,
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 20),
          ),
          title: Text(event.title, style: const TextStyle(fontFamily: AppTheme.fontName, fontWeight: FontWeight.w600, fontSize: 13)),
          subtitle: Text('${event.cycleName} • Day ${event.dayInCycle}',
              style: const TextStyle(fontFamily: AppTheme.fontName, fontSize: 11, color: AppTheme.gray)),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: event.status == 'completed' ? AppTheme.success.withOpacity(0.12) : AppTheme.warning.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(event.status,
                style: TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: event.status == 'completed' ? AppTheme.success : AppTheme.warning)),
          ),
        ),
      );
  }
}
