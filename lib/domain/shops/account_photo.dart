/// THE PICTURE ON SOMEBODY'S GOOGLE ACCOUNT
///
/// People who sign in with Google have a picture there already, so the app
/// shows it where it used to show their letters (owner, 2026-12-30). Only an
/// address on Google's own picture server is taken: a member record is
/// written by people, and any other address would make every phone in the shop
/// fetch from it.
library;

/// The address to show, or '' when there is none that may be used.
String accountPhoto(Object? address) {
  final text = (address ?? '').toString().trim();
  final uri = Uri.tryParse(text);
  if (uri == null || uri.scheme != 'https' || text.length > 500) return '';
  if (!uri.host.endsWith('.googleusercontent.com')) return '';
  // Google hands out a 96 pixel copy; the large circle on My profile needs
  // more.
  return text.replaceFirst(RegExp(r'=s\d+-c$'), '=s256-c');
}
