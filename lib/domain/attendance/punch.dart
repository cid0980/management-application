/// A PUNCH, AND A REQUEST FOR ONE
///
/// A punch is written once and never edited by the person who made it. Its
/// time is the server's (see the Firestore rules): a phone's clock is the one
/// thing staff can change. A wrong punch is voided by the owner, with a
/// reason, never deleted. Anything the app cannot stamp truthfully (offline,
/// no location, outside the shop, forgotten) is a [PunchRequest] the owner
/// approves. See docs/ATTENDANCE_DESIGN.md.
library;

import 'dart:math' as math;

import '../common/dates.dart';

enum PunchKind { pin, pout }

String punchKindName(PunchKind k) => k == PunchKind.pin ? 'in' : 'out';
PunchKind punchKindOf(Object? v) => v == 'out' ? PunchKind.pout : PunchKind.pin;

class Punch {
  const Punch({
    required this.id,
    required this.uid,
    required this.kind,
    required this.at,
    this.source = 'self',
    this.by = '',
    this.lat,
    this.lng,
    this.accuracyM,
    this.distanceM,
    this.outsideShop = false,
    this.note = '',
    this.voided = false,
    this.voidReason = '',
    this.voidBy = '',
  });

  final String id;
  final String uid;
  final PunchKind kind;
  final DateTime at;

  /// 'self' (their own phone), 'owner' (marked by hand), 'request' (approved).
  final String source;
  final String by;
  final double? lat;
  final double? lng;
  final double? accuracyM;
  final double? distanceM;
  final bool outsideShop;
  final String note;
  final bool voided;
  final String voidReason;
  final String voidBy;

  bool get isIn => kind == PunchKind.pin;

  static Punch fromMap(String id, Map<String, Object?> m) {
    double? d(Object? v) => v is num ? v.toDouble() : null;
    return Punch(
      id: id,
      uid: (m['uid'] ?? '').toString(),
      kind: punchKindOf(m['kind']),
      at: normalizeDate(m['at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
      source: (m['source'] ?? 'self').toString(),
      by: (m['by'] ?? '').toString(),
      lat: d(m['lat']),
      lng: d(m['lng']),
      accuracyM: d(m['accuracyM']),
      distanceM: d(m['distanceM']),
      outsideShop: m['outsideShop'] == true,
      note: (m['note'] ?? '').toString(),
      voided: m['void'] == true,
      voidReason: (m['voidReason'] ?? '').toString(),
      voidBy: (m['voidBy'] ?? '').toString(),
    );
  }

  /// Without `at`: the store stamps it (server time for a self punch).
  Map<String, Object?> toMap() => {
    'uid': uid,
    'kind': punchKindName(kind),
    'source': source,
    'by': by,
    if (lat != null) 'lat': lat,
    if (lng != null) 'lng': lng,
    if (accuracyM != null) 'accuracyM': accuracyM,
    if (distanceM != null) 'distanceM': distanceM,
    'outsideShop': outsideShop,
    'note': note,
    'void': voided,
  };

  Punch copyWith({
    DateTime? at,
    bool? voided,
    String? voidReason,
    String? voidBy,
  }) => Punch(
    id: id,
    uid: uid,
    kind: kind,
    at: at ?? this.at,
    source: source,
    by: by,
    lat: lat,
    lng: lng,
    accuracyM: accuracyM,
    distanceM: distanceM,
    outsideShop: outsideShop,
    note: note,
    voided: voided ?? this.voided,
    voidReason: voidReason ?? this.voidReason,
    voidBy: voidBy ?? this.voidBy,
  );
}

/// Why a punch could not be made directly.
enum RequestReason { offline, forgot, noLocation, outsideShop, notOnWifi }

enum RequestStatus { pending, approved, refused }

class PunchRequest {
  const PunchRequest({
    required this.id,
    required this.uid,
    required this.kind,
    required this.claimedAt,
    required this.reason,
    this.note = '',
    this.createdAt,
    this.status = RequestStatus.pending,
    this.decidedBy = '',
    this.decidedAt,
    this.name = '',
  });

  final String id;
  final String uid;
  final PunchKind kind;

  /// The phone's time: only a claim, until the owner confirms it.
  final DateTime claimedAt;
  final RequestReason reason;
  final String note;
  final DateTime? createdAt;
  final RequestStatus status;
  final String decidedBy;
  final DateTime? decidedAt;

  /// Who asked, as they are called in the shop (for the owner's list).
  final String name;

  bool get pending => status == RequestStatus.pending;

  static PunchRequest fromMap(String id, Map<String, Object?> m) =>
      PunchRequest(
        id: id,
        uid: (m['uid'] ?? '').toString(),
        kind: punchKindOf(m['kind']),
        claimedAt:
            normalizeDate(m['claimedAt']) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        reason: RequestReason.values.firstWhere(
          (r) => r.name == m['reason'],
          orElse: () => RequestReason.forgot,
        ),
        note: (m['note'] ?? '').toString(),
        createdAt: normalizeDate(m['createdAt']),
        // Without case or spaces: "Approved" is approved, not waiting again.
        status: RequestStatus.values.firstWhere(
          (s) => s.name == (m['status'] ?? '').toString().trim().toLowerCase(),
          orElse: () => RequestStatus.pending,
        ),
        decidedBy: (m['decidedBy'] ?? '').toString(),
        decidedAt: normalizeDate(m['decidedAt']),
        name: (m['name'] ?? '').toString(),
      );

  /// Without `createdAt`: the store stamps it with server time.
  Map<String, Object?> toMap() => {
    'uid': uid,
    'kind': punchKindName(kind),
    'claimedAt': claimedAt.toIso8601String(),
    'reason': reason.name,
    'note': note,
    'status': status.name,
    'name': name,
  };
}

/// Metres between two points on the earth (haversine).
double distanceMeters(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}
