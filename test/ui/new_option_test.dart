// Adding an option, the one way: "+ New" on every list, and a question first
// when it looks like one the shop already has.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/widgets/new_option.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart';

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SizedBox(width: 400, child: child)),
);

const _issues = ['Battery draining', 'Not charging', 'Display broken'];

void main() {
  group('askNewOption', () {
    late BuildContext ctx;
    Future<void> host(WidgetTester tester) async {
      await tester.pumpWidget(
        _app(
          Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox();
            },
          ),
        ),
      );
    }

    Future<void> typeIt(WidgetTester tester, String v) async {
      await tester.enterText(find.byKey(const Key('new-value')), v);
      await tester.tap(find.byKey(const Key('new-value-save')));
      await tester.pumpAndSettle();
    }

    testWidgets('close to one it has: asks, and "Use" picks the old one', (
      tester,
    ) async {
      await host(tester);
      NewOption? got;
      askNewOption(
        ctx,
        existing: _issues,
        sharedWords: true,
      ).then((r) => got = r);
      await tester.pumpAndSettle();
      await typeIt(tester, 'Battery dropping');
      expect(find.byKey(const Key('similar-title')), findsOneWidget);
      expect(find.text('Use “Battery draining”'), findsOneWidget);
      await tester.tap(find.byKey(const Key('similar-use-Battery draining')));
      await tester.pumpAndSettle();
      expect(got!.value, 'Battery draining');
      expect(got!.isNew, isFalse);
    });

    testWidgets('close, but the owner says add it: it is new', (tester) async {
      await host(tester);
      NewOption? got;
      askNewOption(
        ctx,
        existing: _issues,
        sharedWords: true,
      ).then((r) => got = r);
      await tester.pumpAndSettle();
      await typeIt(tester, 'Battery dropping');
      await tester.tap(find.byKey(const Key('similar-add-new')));
      await tester.pumpAndSettle();
      expect(got!.value, 'Battery dropping');
      expect(got!.isNew, isTrue);
    });

    testWidgets('close, and cancelled: nothing is added', (tester) async {
      await host(tester);
      NewOption? got = const NewOption('x', isNew: true);
      var done = false;
      askNewOption(ctx, existing: _issues, sharedWords: true).then((r) {
        got = r;
        done = true;
      });
      await tester.pumpAndSettle();
      await typeIt(tester, 'Battery dropping');
      await tester.tap(find.byKey(const Key('similar-cancel')));
      await tester.pumpAndSettle();
      expect(done, isTrue);
      expect(got, isNull);
    });

    testWidgets('nothing like it: added at once, no question', (tester) async {
      await host(tester);
      NewOption? got;
      askNewOption(
        ctx,
        existing: _issues,
        sharedWords: true,
      ).then((r) => got = r);
      await tester.pumpAndSettle();
      await typeIt(tester, 'Data recovery');
      expect(find.byKey(const Key('similar-title')), findsNothing);
      expect(got!.value, 'Data recovery');
      expect(got!.isNew, isTrue);
    });

    testWidgets('the very same one (case and spaces aside): that one is used, '
        'in the list\'s spelling', (tester) async {
      await host(tester);
      NewOption? got;
      askNewOption(
        ctx,
        existing: _issues,
        sharedWords: true,
      ).then((r) => got = r);
      await tester.pumpAndSettle();
      await typeIt(tester, '  not   CHARGING ');
      expect(find.byKey(const Key('similar-title')), findsNothing);
      expect(got!.value, 'Not charging');
      expect(got!.isNew, isFalse);
    });

    testWidgets('typed already (a "+ Add" chip): no box, straight to the '
        'check', (tester) async {
      await host(tester);
      askNewOption(
        ctx,
        existing: _issues,
        sharedWords: true,
        typed: 'Battery dropping',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('new-value')), findsNothing);
      expect(find.byKey(const Key('similar-title')), findsOneWidget);
    });
  });

  group('the rows', () {
    testWidgets('ToggleRow: "+ New" files a new one; a close one asks first', (
      tester,
    ) async {
      final added = <String>[];
      final toggled = <String>[];
      await tester.pumpWidget(
        _app(
          ToggleRow(
            keyPrefix: 'issue',
            values: _issues,
            picked: const {},
            onToggle: (v, on) => on ? toggled.add(v) : toggled.remove(v),
            onAdd: added.add,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('new-issue')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('new-value')),
        'Data recovery',
      );
      await tester.tap(find.byKey(const Key('new-value-save')));
      await tester.pumpAndSettle();
      expect(added, ['Data recovery']);

      await tester.tap(find.byKey(const Key('new-issue')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('new-value')),
        'Battery dropping',
      );
      await tester.tap(find.byKey(const Key('new-value-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('similar-use-Battery draining')));
      await tester.pumpAndSettle();
      expect(toggled, ['Battery draining']);
      expect(added, ['Data recovery'], reason: 'nothing new for the close one');
    });

    testWidgets('ToggleRow: what is typed and not on the list is "+ Add …"', (
      tester,
    ) async {
      final added = <String>[];
      await tester.pumpWidget(
        _app(
          ToggleRow(
            keyPrefix: 'issue',
            values: _issues,
            picked: const {},
            typed: 'Data recovery',
            onToggle: (_, _) {},
            onAdd: added.add,
          ),
        ),
      );
      expect(find.byKey(const Key('create-issue')), findsOneWidget);
      expect(find.byKey(const Key('new-issue')), findsNothing);
      await tester.tap(find.byKey(const Key('create-issue')));
      await tester.pumpAndSettle();
      expect(added, ['Data recovery']);
    });

    testWidgets('ChoiceRow: "+ New" at the end, for the shop\'s own words', (
      tester,
    ) async {
      final added = <String>[];
      await tester.pumpWidget(
        _app(
          ChoiceRow<String>(
            values: const ['Rent', 'Tea & food'],
            selected: 'Rent',
            labelOf: (v) => v,
            onPicked: (_) {},
            addKey: const Key('new-kind'),
            onAdd: added.add,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('new-kind')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('new-value')), 'Internet');
      await tester.tap(find.byKey(const Key('new-value-save')));
      await tester.pumpAndSettle();
      expect(added, ['Internet']);
    });

    testWidgets('PickRow: a typo of a brand asks (names are typo-close only)', (
      tester,
    ) async {
      final added = <String>[];
      final picked = <String>[];
      await tester.pumpWidget(
        _app(
          PickRow(
            keyPrefix: 'brand',
            values: const ['Samsung', 'Apple'],
            onPicked: picked.add,
            onAdd: added.add,
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('new-brand')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('new-value')), 'Samsng');
      await tester.tap(find.byKey(const Key('new-value-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('similar-title')), findsOneWidget);
      await tester.tap(find.byKey(const Key('similar-use-Samsung')));
      await tester.pumpAndSettle();
      expect(picked, ['Samsung']);
      expect(added, isEmpty);
    });
  });

  // THE GUARD. A screen that picks from a Settings list but cannot add to it is
  // the same complaint on a new page every time. Any file under lib/ui that
  // uses an OptionKind list must also file new values on that same list.
  test('every screen that picks from a Settings list can add to it', () {
    final problems = <String>[];
    final skip = {
      // The Settings screen IS the editor of these lists.
      'settings_screen.dart',
      // Names and hints for the lists, not a place that picks from one.
      'value_labels.dart',
      'display_labels.dart',
      'new_option.dart',
      // Matches a brand the laptop read with the shop's own; nothing to pick.
      'repair_drafts.dart',
      'purchase_drafts.dart',
      // Lists the people; a new one is added with the outside person form
      // (contact_person_form.dart), which files the name.
      'outside_labour_screen.dart',
    };
    for (final f
        in Directory('lib/ui')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final name = f.path.split('/').last;
      if (skip.contains(name)) continue;
      final src = f.readAsStringSync();
      final kinds = {
        for (final m in RegExp(r'OptionKind\.(\w+)').allMatches(src)) m[1]!,
      };
      for (final k in kinds) {
        final files = RegExp(
          r'(fileOption|addOption|_addTo)\(\s*(context,\s*)?OptionKind\.' + k,
        );
        // A supplier or an outside person is added in the one form for them,
        // which files the name (contact_person_form.dart; owner, 2026-12-29).
        final form = const {
          'suppliers': 'ContactKind.supplier',
          'outsideLabour': 'ContactKind.outsidePerson',
        }[k];
        if (form != null && src.contains(form)) continue;
        if (!files.hasMatch(src)) {
          problems.add('$name uses OptionKind.$k but never adds to it');
        }
      }
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
