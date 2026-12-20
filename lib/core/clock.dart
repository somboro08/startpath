/// Injectable clock for testable week boundaries and relative dates.
abstract class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

class FakeClock implements Clock {
  FakeClock(this._now);

  DateTime _now;

  @override
  DateTime now() => _now;

  void set(DateTime value) => _now = value;

  void advance(Duration d) => _now = _now.add(d);
}

/// Returns the Monday 00:00 of the week containing [date].
DateTime startOfWeek(DateTime date) {
  final day = date.weekday; // 1 = Mon … 7 = Sun
  final monday = date.subtract(Duration(days: day - 1));
  return DateTime(monday.year, monday.month, monday.day);
}
