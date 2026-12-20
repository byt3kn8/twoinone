import 'database.dart';

/// When the morning and evening rounds should be done by on a farm, as
/// minutes after midnight in phone time. Kept as plain minutes (not
/// Flutter's TimeOfDay) so the data layer has no UI imports.
class RoundTimes {
  const RoundTimes({required this.morning, required this.evening});

  /// The farm's saved times.
  RoundTimes.of(Farm farm) : this(morning: farm.morningDueMinute, evening: farm.eveningDueMinute);

  /// 10:00 AM and 8:00 PM. Same as the column defaults in tables.dart.
  static const defaults = RoundTimes(morning: 10 * 60, evening: 20 * 60);

  final int morning;
  final int evening;

  /// The database refuses anything else, so the form checks it first.
  bool get isValid => 0 <= morning && morning < evening && evening < 24 * 60;

  /// Minutes after midnight for [t].
  static int minuteOf(DateTime t) => t.hour * 60 + t.minute;

  /// Is a round of either type past its time and not done at [now]?
  bool isLate(DateTime now, {required bool morningDone, required bool eveningDone}) {
    final m = minuteOf(now);
    return (m >= morning && !morningDone) || (m >= evening && !eveningDone);
  }
}
