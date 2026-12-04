/// WHETHER THE SERVER IS TELLING THIS PHONE THINGS
///
/// The phone works out team news itself while the app runs, and the shop's
/// Cloud Functions send the same news as push. Doing both would show every
/// event twice. So the phone's own copy steps aside only when push is proven
/// to work: this phone is registered AND the server has sent something for
/// this shop recently (it writes the time after every push it sends). If the
/// functions are not deployed, or broken, nothing is marked and the phone
/// keeps telling people itself — it never goes quiet by mistake.
library;

/// How long a quiet server is still trusted. A shop with nothing happening
/// for this long has nothing to announce either way.
const Duration kPushTrust = Duration(days: 45);

/// Whether push covers this phone's team news now.
bool pushIsLive({
  required bool registered,
  required DateTime? serverLastSentAt,
  required DateTime now,
}) {
  if (!registered || serverLastSentAt == null) return false;
  final age = now.difference(serverLastSentAt);
  // A time in the future is a clock gone wrong: not trusted.
  return !age.isNegative && age <= kPushTrust;
}
