/// A WI-FI OF THE SHOP
///
/// The name people see and the router's own number (its BSSID). The name
/// alone is not enough: anybody can give their phone's hotspot the shop's
/// name and punch from home.
class ShopWifi {
  const ShopWifi({required this.name, required this.id});

  final String name;

  /// "a4:2b:b0:11:22:33", small letters.
  final String id;

  static ShopWifi? fromMap(Object? v) {
    if (v is! Map) return null;
    final name = (v['name'] ?? '').toString();
    final id = (v['id'] ?? '').toString().trim().toLowerCase();
    return name.isEmpty || id.isEmpty ? null : ShopWifi(name: name, id: id);
  }

  Map<String, Object?> toMap() => {'name': name, 'id': id};

  /// The same router. Its 2.4 and 5 GHz sides have numbers of their own that
  /// differ only at the ends, so with the same name the middle four parts
  /// are enough.
  bool sameRouter(ShopWifi other) {
    if (id == other.id) return true;
    if (name != other.name) return false;
    final a = id.split(':');
    final b = other.id.split(':');
    if (a.length != 6 || b.length != 6) return false;
    for (var i = 1; i < 5; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is ShopWifi && other.name == name && other.id == id;

  @override
  int get hashCode => Object.hash(name, id);
}
