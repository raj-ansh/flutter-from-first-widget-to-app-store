import 'package:material_ui/material_ui.dart';

/// The first day on or after [from] that is not a Sunday.
DateTime nextDeliveryDay(DateTime from) {
  var day = DateTime(from.year, from.month, from.day);
  while (day.weekday == DateTime.sunday) {
    day = day.add(const Duration(days: 1));
  }
  return day;
}

/// Date, time and date-range pickers.
class PickersDemo extends StatefulWidget {
  const PickersDemo({super.key});

  @override
  State<PickersDemo> createState() => _PickersDemoState();
}

class _PickersDemoState extends State<PickersDemo> {
  DateTime? _date;
  TimeOfDay? _time;
  DateTimeRange? _stay;

  // #docregion date
  Future<void> _pickDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      helpText: 'Select delivery date',
      // The initial date must satisfy selectableDayPredicate.
      initialDate: _date ?? nextDeliveryDay(today),
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 60)),
      selectableDayPredicate: (day) => day.weekday != DateTime.sunday,
    );
    if (picked == null || !mounted) return; // canceled, or page closed
    setState(() => _date = picked);
  }
  // #enddocregion date

  // #docregion time
  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() => _time = picked);
  }
  // #enddocregion time

  Future<void> _pickStay() async {
    final today = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: _stay,
    );
    if (picked == null || !mounted) return;
    setState(() => _stay = picked);
  }

  @override
  Widget build(BuildContext context) {
    // #docregion format
    final l10n = MaterialLocalizations.of(context);
    final dateText = _date == null
        ? 'No date selected'
        : l10n.formatMediumDate(_date!);
    final timeText = _time == null
        ? 'No time selected'
        : _time!.format(context);
    // #enddocregion format
    final stayText = _stay == null
        ? 'No dates selected'
        : '${l10n.formatShortDate(_stay!.start)} to '
              '${l10n.formatShortDate(_stay!.end)} '
              '(${_stay!.duration.inDays} nights)';

    return Scaffold(
      appBar: AppBar(title: const Text('Pickers')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.calendar_today),
            title: const Text('Delivery date'),
            subtitle: Text(dateText),
            onTap: _pickDate,
          ),
          ListTile(
            leading: const Icon(Icons.schedule),
            title: const Text('Delivery time'),
            subtitle: Text(timeText),
            onTap: _pickTime,
          ),
          ListTile(
            leading: const Icon(Icons.date_range),
            title: const Text('Hotel stay'),
            subtitle: Text(stayText),
            onTap: _pickStay,
          ),
        ],
      ),
    );
  }
}
