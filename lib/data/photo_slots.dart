/// ONE STORAGE NUMBER, ONE PHOTO
///
/// Each photo is stored under a number taken from the month's counter
/// (`shops/<shop>/photos/<month>/<number>.jpg`). A number whose upload
/// failed is kept, so the next photo uses it rather than spending another.
///
/// The kept number used to be held from the moment it was taken until its
/// upload finished, so a second photo sent meanwhile (a camera shot while
/// another was still going up, or a photo kept offline being sent as a new
/// one was taken) was handed the same number, and the second upload went
/// over the first. On 20 Dec 2026 a phone's front photo became the seller's
/// ID card that way. Now a kept number goes to one photo only, and is kept
/// again only when that photo's upload failed outright.
library;

class PhotoSlotKeeper {
  ({String month, int slot})? _kept;

  /// The kept number for [month], taken: no other photo gets it unless it
  /// is given back. Null when none is kept for this month.
  int? take(String month) {
    final kept = _kept;
    if (kept == null || kept.month != month) return null;
    _kept = null;
    return kept.slot;
  }

  /// [slot] was taken but nothing was stored under it: the next photo of
  /// [month] may use it. Not for an upload that timed out, which may still
  /// land.
  void giveBack(String month, int slot) => _kept = (month: month, slot: slot);
}
