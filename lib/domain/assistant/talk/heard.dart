/// ONE FACT PICKED OUT OF WHAT WAS SAID
library;

/// Why a fact is asked about before it is put in.
enum Doubt {
  /// "samsug": the nearest word the shop knows. "Did you mean Samsung?"
  spelling,

  /// "12 rom": no phone has that. "128GB?"
  size,

  /// An amount said with nothing to say what it is for.
  amount,

  /// "64GB ram": that is a storage size, so it is asked as the storage.
  otherBox,

  /// Far from what the shop has paid for this phone before.
  unusual,

  /// Selling for no more than was paid.
  loss,
}

class Heard {
  const Heard(this.field, this.value, {this.doubt, this.said = ''});

  /// The form's own field name, as its draft keeps it.
  final String field;
  final String value;

  /// Null when it is plain. Otherwise it is asked, never put in silently
  /// (owner, 30 Dec 2026).
  final Doubt? doubt;

  /// The word as it was said, for the question.
  final String said;

  @override
  String toString() =>
      '$field=$value${doubt == null ? '' : ' (${doubt!.name}? "$said")'}';
}
