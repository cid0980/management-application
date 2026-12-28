import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/domain/shops/membership.dart';
import 'package:fm_shop/domain/shops/permissions.dart';

void main() {
  group('role switches start as each role was before them', () {
    test('admin starts with everything', () {
      for (final p in Perm.values) {
        expect(RolePermissions.starting.allows(ShopRole.admin, p), isTrue);
      }
    });

    test('staff start with what staff could do', () {
      const r = RolePermissions.starting;
      expect(r.allows(ShopRole.staff, Perm.billMake), isTrue);
      expect(r.allows(ShopRole.staff, Perm.repairTake), isTrue);
      expect(r.allows(ShopRole.staff, Perm.collectDue), isFalse);
      expect(r.allows(ShopRole.staff, Perm.settings), isFalse);
      expect(r.allows(ShopRole.staff, Perm.billCancel), isFalse);
      expect(r.countOn(ShopRole.staff), kStaffStart.length);
    });

    test("staff's cost and profit start as the old Settings switch", () {
      const r = RolePermissions.starting;
      expect(r.allows(ShopRole.staff, Perm.seeCosts), isFalse);
      expect(
        r.allows(ShopRole.staff, Perm.seeCosts, staffSeeCosts: true),
        isTrue,
      );
      // Once the owner sets it on the roles page, that wins.
      final set = r.withValue(ShopRole.staff, Perm.seeCosts, false);
      expect(
        set.allows(ShopRole.staff, Perm.seeCosts, staffSeeCosts: true),
        isFalse,
      );
    });

    test('a technician starts with repairs only', () {
      const r = RolePermissions.starting;
      expect(r.allows(ShopRole.technician, Perm.repairTake), isTrue);
      expect(r.allows(ShopRole.technician, Perm.billMake), isFalse);
      expect(r.allows(ShopRole.technician, Perm.phoneBuy), isFalse);
    });
  });

  test('stored switches read back; unknown keys are skipped', () {
    final r = RolePermissions.fromMap({
      'admin': {'reports': false, 'noSuchSwitch': true},
      'staff': {'salary': true},
      'technician': 'not a map',
      'updatedAt': '2026-12-28',
    });
    expect(r.allows(ShopRole.admin, Perm.reports), isFalse);
    expect(r.allows(ShopRole.admin, Perm.salary), isTrue);
    expect(r.allows(ShopRole.staff, Perm.salary), isTrue);
    expect(r.allows(ShopRole.technician, Perm.repairTake), isTrue);
    expect(RolePermissions.fromMap(null).allows(ShopRole.staff, Perm.billMake),
        isTrue);
  });

  test('every switch has a group', () {
    for (final p in Perm.values) {
      expect(PermGroup.values, contains(groupOf(p)));
    }
  });

  test('the technician role is read back, and unknown roles grant least', () {
    expect(roleFrom('technician'), ShopRole.technician);
    expect(roleFrom('manager'), ShopRole.staff);
  });

  group('who may do what on this phone', () {
    test('a local admin is the owner and may do everything', () async {
      final auth = AuthState();
      await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
      expect(auth.isOwner, isTrue);
      for (final p in Perm.values) {
        expect(auth.can(p), isTrue);
      }
    });

    test('local staff follow the switches', () async {
      final auth = AuthState();
      await auth.signInLocally(email: 's@shop.com', role: Role.staff);
      expect(auth.isOwner, isFalse);
      expect(auth.can(Perm.billMake), isTrue);
      expect(auth.can(Perm.reports), isFalse);
      // Only the owner changes the switches.
      expect(
        await auth.setRolePermission(ShopRole.staff, Perm.reports, true),
        isNotNull,
      );
      expect(auth.can(Perm.reports), isFalse);
    });

    test('the owner turns a switch on and off', () async {
      final auth = AuthState();
      await auth.signInLocally(email: 'o@shop.com', role: Role.admin);
      expect(
        await auth.setRolePermission(ShopRole.staff, Perm.reports, true),
        isNull,
      );
      expect(auth.roles.allows(ShopRole.staff, Perm.reports), isTrue);
      await auth.resetRole(ShopRole.staff);
      expect(auth.roles.allows(ShopRole.staff, Perm.reports), isFalse);
    });
  });
}
