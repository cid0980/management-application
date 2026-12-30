import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:fm_shop/app/auth_state.dart';
import 'package:fm_shop/data/expense_repository.dart';
import 'package:fm_shop/domain/common/form_draft.dart';
import 'package:fm_shop/domain/expenses/expense.dart';
import 'package:fm_shop/l10n/app_localizations.dart';
import 'package:fm_shop/ui/screens/expenses/expense_list_screen.dart';
import 'package:fm_shop/ui/widgets/shop_ui.dart' show SearchMemory;

Future<InMemoryExpenseStore> pumpExpenses(
  WidgetTester tester, {
  required Role role,
  List<Expense> seed = const [],
  Locale? locale,
  Size size = const Size(540, 1600),
  DraftStore? draftStore,
}) async {
  final drafts = draftStore ?? InMemoryDraftStore();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  final auth = AuthState();
  await auth.signInLocally(email: 'a@b.c', role: role);
  final store = InMemoryExpenseStore(seed: seed);
  addTearDown(auth.dispose);
  addTearDown(store.dispose);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: auth),
        ChangeNotifierProvider<ExpenseRepository>.value(value: store),
        Provider<DraftStore>.value(value: drafts),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ExpenseListScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return store;
}

void main() {
  testWidgets('tea: the amount, one tap for what for, save', (tester) async {
    final store = await pumpExpenses(tester, role: Role.staff);
    expect(find.text('No expenses yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('expenses-new')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expense-amount')), '60');
    await tester.tap(find.byKey(const Key('expense-kind-Tea & food')));
    await tester.pump();
    // No usual way set: nothing is picked, and Save asks (owner, 30 Dec).
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();
    expect(store.expenses, isEmpty);
    expect(find.text('Pick how it was paid'), findsOneWidget);
    await tester.tap(find.byKey(const Key('expense-method-Cash')));
    await tester.pumpAndSettle();
    expect(find.text('Pick how it was paid'), findsNothing);
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();

    final saved = store.expenses.single;
    expect(saved.amount, 60);
    expect(saved.kind, 'Tea & food');
    expect(saved.method, 'Cash');
    // On the list, under today, with today's total.
    expect(find.byKey(Key('expense-${saved.id}')), findsOneWidget);
    expect(find.text('₹60'), findsWidgets);
  });

  testWidgets('the calculator adds up the items from what is in the box, and '
      'Use puts the total in', (tester) async {
    final store = await pumpExpenses(tester, role: Role.staff);
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await tap('expenses-new');
    await tester.enterText(find.byKey(const Key('expense-amount')), '100');
    await tap('expense-calc');
    expect(find.text('Total ₹100'), findsOneWidget);
    // 100 + 45 × 2: times first.
    for (final k in ['plus', '4', '5', 'times', '2']) {
      await tap('calc-key-$k');
    }
    expect(find.text('100 + 45 × 2'), findsOneWidget);
    expect(find.text('Total ₹190'), findsOneWidget);
    await tap('calc-back');
    expect(find.text('Total ₹145'), findsOneWidget);
    await tap('calc-key-3');
    await tap('calc-use');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('expense-amount')))
          .controller!
          .text,
      '235',
    );
    await tap('expense-kind-Tea & food');
    await tap('expense-method-Cash');
    await tap('expense-save');
    expect(store.expenses.single.amount, 235);
  });

  testWidgets('closed without Use, or cleared, the amount stays as it was', (
    tester,
  ) async {
    await pumpExpenses(tester, role: Role.staff);
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await tap('expenses-new');
    await tester.enterText(find.byKey(const Key('expense-amount')), '60');
    await tap('expense-calc');
    await tap('calc-key-plus');
    await tap('calc-key-9');
    await tap('sheet-close');
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('expense-amount')))
          .controller!
          .text,
      '60',
    );
    await tap('expense-calc');
    await tap('calc-clear');
    // Nothing to put in: Use cannot be pressed.
    expect(
      tester.widget<FilledButton>(find.byKey(const Key('calc-use'))).onPressed,
      isNull,
    );
  });

  testWidgets('pulled down half-typed, it comes back the same; saving or the '
      'X clears it', (tester) async {
    final drafts = InMemoryDraftStore();
    await pumpExpenses(tester, role: Role.staff, draftStore: drafts);

    Future<void> open() async {
      await tester.tap(find.byKey(const Key('expenses-new')));
      await tester.pumpAndSettle();
    }

    // A swipe down asks before closing a half-typed sheet, as Back does
    // (owner, 2026-12-21), and leaving keeps what was typed.
    await open();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.enterText(find.byKey(const Key('expense-amount')), '45');
    await tester.tap(find.byKey(const Key('expense-kind-Tea & food')));
    await tester.pump();
    final top = tester.getTopLeft(find.byType(BottomSheet));
    await tester.dragFrom(top + const Offset(270, 12), const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('leave-confirm')), findsOneWidget);
    await tester.tap(find.byKey(const Key('leave-confirm')));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);

    // Opened again: the same amount and the same kind.
    await open();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('expense-amount')))
          .controller!
          .text,
      '45',
    );

    // Saved: the next one starts empty.
    await tester.ensureVisible(find.byKey(const Key('expense-method-Cash')));
    await tester.tap(find.byKey(const Key('expense-method-Cash')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();
    await open();
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('expense-amount')))
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('a kind of spending the list does not have: "+ New" at the '
      'front of the row, picked and saved', (tester) async {
    final store = await pumpExpenses(tester, role: Role.staff);
    await tester.tap(find.byKey(const Key('expenses-new')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expense-amount')), '799');
    await tester.tap(find.byKey(const Key('expense-kind-new')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new-value')), 'Internet');
    await tester.tap(find.byKey(const Key('new-value-save')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('expense-method-UPI')));
    await tester.tap(find.byKey(const Key('expense-method-UPI')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();
    expect(store.expenses.single.kind, 'Internet');
  });

  testWidgets('a kind close to one it has asks first ("Shop supply")', (
    tester,
  ) async {
    await pumpExpenses(tester, role: Role.staff);
    await tester.tap(find.byKey(const Key('expenses-new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expense-kind-new')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('new-value')), 'Shop supply');
    await tester.tap(find.byKey(const Key('new-value-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('similar-title')), findsOneWidget);
    expect(find.text('Use “Shop supplies”'), findsOneWidget);
  });

  testWidgets('forgetting what it was for says so instead of saving', (
    tester,
  ) async {
    final store = await pumpExpenses(tester, role: Role.admin);
    await tester.tap(find.byKey(const Key('expenses-new')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expense-amount')), '120');
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();
    expect(store.expenses, isEmpty);
    expect(find.text('Pick what it was for'), findsOneWidget);

    // And with no amount, the amount.
    await tester.enterText(find.byKey(const Key('expense-amount')), '');
    await tester.tap(find.byKey(const Key('expense-kind-Transport')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();
    expect(find.text('Type how much was paid'), findsOneWidget);
    expect(store.expenses, isEmpty);
  });

  testWidgets('staff cannot change one already saved; the owner can delete', (
    tester,
  ) async {
    final rent = Expense(
      id: 'r',
      amount: 15000,
      kind: 'Rent',
      method: 'UPI',
      spentAt: DateTime.now(),
    );
    await pumpExpenses(tester, role: Role.staff, seed: [rent]);
    await tester.tap(find.byKey(const Key('expense-r')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('expense-save')), findsNothing);
    expect(find.byKey(const Key('expense-delete')), findsNothing);
    expect(
      find.text(
        'Only the owner can change or delete an expense once it is saved.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('the search box narrows the list; the totals stay whole', (
    tester,
  ) async {
    addTearDown(SearchMemory.clear);
    final now = DateTime.now();
    await pumpExpenses(
      tester,
      role: Role.admin,
      seed: [
        Expense(id: 'r', amount: 15000, kind: 'Rent', spentAt: now),
        Expense(
          id: 't',
          amount: 40,
          kind: 'Tea',
          note: 'Tea for the team',
          spentAt: now,
        ),
      ],
    );
    expect(find.byKey(const Key('expense-r')), findsOneWidget);
    expect(find.byKey(const Key('expense-t')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('expense-search')), 'team');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('expense-r')), findsNothing);
    expect(find.byKey(const Key('expense-t')), findsOneWidget);
    expect(find.byKey(const Key('expenses-totals')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('expense-search')), 'xyz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('expense-no-match')), findsOneWidget);
  });

  testWidgets('the owner deletes, after a yes from the bottom', (tester) async {
    final rent = Expense(
      id: 'r',
      amount: 15000,
      kind: 'Rent',
      spentAt: DateTime.now(),
    );
    final store = await pumpExpenses(tester, role: Role.admin, seed: [rent]);
    await tester.tap(find.byKey(const Key('expense-r')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expense-delete')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byKey(const Key('expense-delete-confirm')));
    await tester.pumpAndSettle();
    expect(store.expenses, isEmpty);
  });

  testWidgets('the usual tea is one tap and Save', (tester) async {
    final tea = Expense(
      id: 't',
      amount: 60,
      kind: 'Tea & food',
      spentAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    final store = await pumpExpenses(tester, role: Role.staff, seed: [tea]);
    await tester.tap(find.byKey(const Key('expenses-new')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('expense-again-0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('expense-save')));
    await tester.pumpAndSettle();
    expect(store.expenses, hasLength(2));
    final today = store.expenses.first;
    expect(today.amount, 60);
    expect(today.kind, 'Tea & food');
    expect(today.spentAt.day, DateTime.now().day);
  });

  for (final lang in ['ta', 'hi']) {
    testWidgets('fits a small phone in $lang: list, form, a missing field', (
      tester,
    ) async {
      final now = DateTime.now();
      await pumpExpenses(
        tester,
        role: Role.admin,
        locale: Locale(lang),
        size: const Size(360, 640),
        seed: [
          Expense(
            id: 'a',
            amount: 1800,
            kind: 'Shop supplies',
            note: 'A54 display from the supplier on Ritchie Street',
            method: 'UPI',
            spentAt: now,
            paidByName: 'Mani',
          ),
          Expense(id: 'b', amount: 15000, kind: 'Electricity', spentAt: now),
        ],
      );
      await tester.tap(find.byKey(const Key('expenses-new')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('expense-save')));
      await tester.pumpAndSettle();
      // An overflow anywhere fails the test by itself.
      expect(tester.takeException(), isNull);
    });
  }
}
