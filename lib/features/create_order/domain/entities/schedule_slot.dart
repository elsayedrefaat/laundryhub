import 'package:equatable/equatable.dart';

/// Named `SlotPeriod` (not `DayPeriod`) to avoid colliding with Flutter's
/// own `material.dart` `DayPeriod` (AM/PM) enum.
enum SlotPeriod { morning, afternoon }

/// A pickup or delivery date + time-of-day period selection.
class ScheduleSlot extends Equatable {
  const ScheduleSlot({required this.date, required this.period});

  final DateTime date;
  final SlotPeriod period;

  String get timeLabel => period == SlotPeriod.morning ? '09:00 AM' : '02:00 PM';

  @override
  List<Object?> get props => [date, period];
}
