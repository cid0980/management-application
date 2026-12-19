/// No text reading on this platform (the web preview).
bool get canReadText => false;

/// Always null here.
Future<String?> readTextWithCamera() async => null;

/// Always null here.
Future<String?> readTextFromGallery() async => null;
