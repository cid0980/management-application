/// THE MEMORY PHONES ARE REALLY MADE WITH
///
/// "56GB RAM" is a slip of the finger or of the ear (owner, 30 December
/// 2026): refused by the forms and asked about by the assistant.
library;

/// In GB.
const List<int> kRealRam = [1, 2, 3, 4, 6, 8, 10, 12, 16, 18, 24, 32];
const List<int> kRealStorage = [4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048];

/// Whether [size] ("8GB", "1 TB") is one of [real]. True for anything not
/// written as whole GB or TB: "512MB", "1.5GB" and a shop's own words are not
/// for this to judge.
bool isRealSize(String size, List<int> real) {
  final m = RegExp(
    r'^(\d+)\s*(GB|TB)$',
    caseSensitive: false,
  ).firstMatch(size.trim());
  if (m == null) return true;
  final n = int.parse(m[1]!);
  return real.contains(m[2]!.toUpperCase() == 'TB' ? n * 1024 : n);
}

const String kNoSuchRam = 'No phone has this much RAM. Check the number';
const String kNoSuchStorage = 'No phone has this storage. Check the number';
