import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// "27 நவ." / "27 नव॰" / "Nov 27": the day and short month in the app's
/// language (#43), falling back to the default where that language's date
/// names are not loaded.
String monthDay(BuildContext context, DateTime d) {
  final lang = Localizations.maybeLocaleOf(context)?.languageCode;
  try {
    return DateFormat.MMMd(lang).format(d);
  } catch (_) {
    return DateFormat.MMMd().format(d);
  }
}
