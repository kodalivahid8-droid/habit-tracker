import 'dart:ui' show TextDirection;
import 'package:intl/intl.dart' hide TextDirection;

/// Date key used in the database, e.g. 2026-12-19.
String dateKey(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

/// Picks left-to-right or right-to-left from the text itself, so English,
/// Malayalam and Arabic each display in the correct direction.
TextDirection textDirectionOf(String text) {
  return Bidi.detectRtlDirectionality(text)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
