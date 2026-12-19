import 'package:intl/intl.dart';

/// Central place for converting & formatting server date/time values.
///
/// The Laravel backend runs with `APP_TIMEZONE=UTC`, so every `clock_in`,
/// `clock_out`, `date`, `start_time` etc. is stored in UTC. We convert them
/// to the device's local time (IST) before showing them.
///
/// If the backend timezone is ever switched to `Asia/Kolkata`, set
/// [serverTimesAreUtc] to `false` so values are shown as-is.
class TimeUtils {
  TimeUtils._();

  static const bool serverTimesAreUtc = true;

  static const String placeholder = '--:--';

  /// Extracts `yyyy-MM-dd` from values like `2026-11-20T00:00:00.000000Z`.
  static String? _datePart(dynamic date) {
    if (date == null) return null;
    final s = date.toString();
    if (s.length < 10) return null;
    return s.substring(0, 10);
  }

  /// Combines a server `date` and a `HH:mm[:ss]` time into a local [DateTime].
  static DateTime? serverDateTime(dynamic date, dynamic time) {
    if (time == null) return null;
    final t = time.toString().trim();
    if (t.isEmpty) return null;

    // Full datetime string (e.g. "2026-11-20 13:13:34" or ISO)
    if (t.length > 8 && t.contains('-')) return parseServerDateTime(t);

    final parts = t.split(':');
    if (parts.length < 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final sec = parts.length > 2 ? int.tryParse(parts[2].split('.').first) ?? 0 : 0;
    if (h == null || m == null) return null;

    final d = _datePart(date) ?? DateFormat('yyyy-MM-dd').format(DateTime.now().toUtc());
    final dp = d.split('-').map(int.tryParse).toList();
    if (dp.length != 3 || dp.contains(null)) return null;

    if (serverTimesAreUtc) {
      return DateTime.utc(dp[0]!, dp[1]!, dp[2]!, h, m, sec).toLocal();
    }
    return DateTime(dp[0]!, dp[1]!, dp[2]!, h, m, sec);
  }

  /// Parses full server datetime strings (`2026-11-20 13:13:34`, ISO with Z).
  static DateTime? parseServerDateTime(dynamic value) {
    if (value == null) return null;
    var s = value.toString().trim();
    if (s.isEmpty) return null;
    final hasZone = s.endsWith('Z') || RegExp(r'[+-]\d{2}:\d{2}$').hasMatch(s);
    s = s.replaceFirst(' ', 'T');
    final parsed = DateTime.tryParse(hasZone || !serverTimesAreUtc ? s : '${s}Z');
    return hasZone || serverTimesAreUtc ? parsed?.toLocal() : parsed;
  }

  /// `13:13` (UTC) on 2026-11-20  ->  `06:43 PM`
  static String formatTime(dynamic date, dynamic time) {
    final dt = serverDateTime(date, time);
    return dt == null ? placeholder : DateFormat('hh:mm a').format(dt);
  }

  /// Local calendar date of a server record (handles UTC day rollover).
  static DateTime? localDate(dynamic date, {dynamic time}) {
    final withTime = serverDateTime(date, time);
    if (withTime != null) return withTime;
    final d = _datePart(date);
    return d == null ? null : DateTime.tryParse(d);
  }

  /// `11.78` -> `11h 47m`, `0.03` -> `2m`, `0` -> `0m`
  static String formatHours(dynamic decimalHours) {
    final h = double.tryParse(decimalHours?.toString() ?? '') ?? 0;
    return formatDuration(Duration(minutes: (h * 60).round()));
  }

  static String formatDuration(Duration d) {
    if (d.isNegative) d = Duration.zero;
    final hours = d.inHours;
    final minutes = d.inMinutes.remainder(60);
    if (hours == 0) return '${minutes}m';
    return '${hours}h ${minutes.toString().padLeft(2, '0')}m';
  }
}
