/// Which day of the batch [on] is. The day the chicks arrive is Day 1
/// (Orem's rule), so a batch that arrived yesterday is on Day 2 today.
///
/// Counts calendar days, not 24-hour blocks, so the time of day the chicks
/// came in does not matter. Days before arrival return 0 or less.
int batchDay(DateTime startDate, DateTime on) {
  // UTC dates have no daylight-saving jumps, so every day is 24 hours.
  final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
  final day = DateTime.utc(on.year, on.month, on.day);
  return day.difference(start).inDays + 1;
}
