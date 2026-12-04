/// PUSH FROM THE SERVER, SO A CLOSED APP STILL HEARS
///
/// The app tells people things while it runs (reminders, team news). This is
/// the other half: after sign-in each phone registers itself for push, and the
/// shop's Cloud Functions (functions/) send a notification when staff do
/// something the owner should know, or an answer comes back. The web preview
/// has none (conditional import), like the reminders.
library;

export 'push_messaging_none.dart'
    if (dart.library.io) 'push_messaging_android.dart';
