import '../../widgets/big_box.dart';

import 'package:flutter/material.dart';

import '../../widgets/field_help.dart';
import '../../widgets/typed_count.dart';

import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/auth_state.dart';
import '../../../app/checkup_watch.dart';
import '../../../data/service_repository.dart';
import '../../../data/settings_repository.dart';
import '../../../domain/inventory/second_hand_device.dart' show kRepairLocks;
import '../../../domain/common/contact_links.dart';
import '../../../domain/inventory/imei.dart';
import '../../../domain/inventory/purchase_costing.dart' show asAmount;
import '../../../domain/service/intake_condition.dart';
import '../../../domain/service/order_validation.dart';
import '../../../domain/service/service_order.dart';
import '../../../domain/settings/shop_settings.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../widgets/imei_scan.dart';
import '../../widgets/input_rules.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/new_option.dart';
import '../../widgets/pattern_lock.dart';
import '../../widgets/save_guard.dart';
import '../../widgets/shop_ui.dart';
import 'intake_parts.dart';
import 'laptop_check.dart';
import 'repair_drafts.dart' show waitingReadings;

/// A PHONE THAT CAME IN DEAD OR WITH NO DISPLAY, ONCE IT TURNS ON
///
/// Its model, IMEI and lock could not be taken down at the counter. The job
/// page says so in one small line, and the same is asked once more before the
/// job is marked Ready (owner, 2026-12-17): without the IMEI the shop cannot
/// match the phone to its own warranty when it comes back.

String missingDetailNames(BuildContext context, List<MissingDetail> missing) =>
    [
      for (final m in missing)
        switch (m) {
          MissingDetail.model => context.l10n.model,
          MissingDetail.imei => 'IMEI',
          MissingDetail.lock => context.l10n.lock,
        },
    ].join(', ');

String _cameIn(BuildContext context, ServiceOrder o) =>
    o.condition == kIntakeDead
    ? context.l10n.repCameInDead
    : context.l10n.repCameInNoDisplay;

/// The small line on the job page. Gone once the details are filled.
class MissingDetailsLine extends StatelessWidget {
  const MissingDetailsLine({super.key, required this.order});

  final ServiceOrder order;

  @override
  Widget build(BuildContext context) => IntakeNote(
    key: const Key('missing-details'),
    title: _cameIn(context, order),
    body: context.l10n.repStillMissing(
      missingDetailNames(context, missingDetails(order)),
    ),
    action: TextButton(
      key: const Key('missing-details-add'),
      onPressed: () => fillMissingDetails(context, order),
      child: Text(context.l10n.repAdd),
    ),
  );
}

enum _BeforeReady { laptop, type, anyway }

/// A job's laptop check, kept apart from the drafts' ones.
String _jobCheck(ServiceOrder o) => 'job-${o.id}';

/// The code, over the job. True once the phone is read.
Future<bool> _checkJob(
  BuildContext context,
  CheckupWatch watch,
  String shopId,
  ServiceOrder order,
) async {
  final key = _jobCheck(order);
  void ask() => watch.start(
    key,
    shopId: shopId,
    label: order.orderNumber.isEmpty ? 'Repair' : 'Repair ${order.orderNumber}',
  );
  final stage = watch.of(key)?.stage;
  if (stage == LaptopStage.read) return true;
  // Closed and opened again: the same check goes on.
  if (stage == null ||
      stage == LaptopStage.failed ||
      stage == LaptopStage.expired) {
    ask();
  }
  watch.attend(key);
  final answer = await showLaptopSheet(
    context,
    watch: watch,
    checkKey: key,
    onAgain: ask,
    form: false,
  );
  return answer == LaptopSheetAnswer.read;
}

/// Asked when a job with missing details is marked Ready. True: go on.
Future<bool> askBeforeReady(BuildContext context, ServiceOrder order) async {
  var now = order;
  final watch = checkupWatchOf(context);
  String? shopId;
  try {
    shopId = context.read<AuthState>().shopId;
  } on ProviderNotFoundException {
    shopId = null;
  }
  final laptop = watch != null && shopId != null;
  while (missingDetails(now).isNotEmpty) {
    if (!context.mounted) return false;
    final picked = await showInputSheet<_BeforeReady>(
      context: context,
      builder: (context) => InputSheet(
        title: Text(context.l10n.repBeforeReady),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${_cameIn(context, now)}. ${context.l10n.repStillMissing(missingDetailNames(context, missingDetails(now)))}',
            ),
            const SizedBox(height: 18),
            if (laptop) ...[
              FilledButton(
                key: const Key('ready-laptop'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(context).pop(_BeforeReady.laptop),
                child: Text(context.l10n.lapTitle),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: const Key('ready-type-in'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(context).pop(_BeforeReady.type),
                child: Text(context.l10n.repTypeIn),
              ),
            ] else
              FilledButton(
                key: const Key('ready-type-in'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () => Navigator.of(context).pop(_BeforeReady.type),
                child: Text(context.l10n.repTypeIn),
              ),
            const SizedBox(height: 10),
            OutlinedButton(
              key: const Key('ready-anyway'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => Navigator.of(context).pop(_BeforeReady.anyway),
              child: Text(context.l10n.repReadyAnyway),
            ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return false;
    if (picked == _BeforeReady.anyway) return true;
    if (picked == _BeforeReady.laptop && laptop) {
      final read = await _checkJob(context, watch, shopId, now);
      if (!context.mounted) return false;
      // Closed while the laptop is at it: back to the question.
      if (!read) continue;
    }
    final filled = await fillMissingDetails(context, now);
    // Closed without saving: back to the question, nothing is marked.
    now = filled ?? now;
  }
  return true;
}

/// Types in what was missing and saves it on the job. Null when closed.
Future<ServiceOrder?> fillMissingDetails(
  BuildContext context,
  ServiceOrder order,
) async {
  final repo = context.read<ServiceRepository>();
  final watch = checkupWatchOf(context);
  final check = watch?.of(_jobCheck(order));
  final read = waitingReadings(context, check);
  final filled = await showInputSheet<ServiceOrder>(
    context: context,
    builder: (_) => _FillSheet(order: order, read: read),
  );
  if (filled == null || !context.mounted) return null;
  final saved = await guardSave(
    context,
    () => repo.save(
      read.isEmpty
          ? filled
          : filled.copyWith(
              ram: read['ram'],
              storage: read['storage'],
              serial: read['serial'],
              checkupId: check!.sessionId,
            ),
      opened: order,
    ),
  );
  if (saved != null && read.isNotEmpty) watch?.stop(_jobCheck(order));
  return saved;
}

class _FillSheet extends StatefulWidget {
  const _FillSheet({required this.order, this.read = const {}});

  final ServiceOrder order;

  /// What the laptop read, already in its boxes.
  final Map<String, String> read;

  @override
  State<_FillSheet> createState() => _FillSheetState();
}

class _FillSheetState extends State<_FillSheet> {
  late final _model = TextEditingController(text: widget.read['model']);
  late final _imei = TextEditingController(text: widget.read['imei']);
  final _code = TextEditingController();

  /// A pick of a lock with a code moves the cursor into its box (R-10).
  final _codeFocus = FocusNode();

  void _toCode(String type) {
    if (type.isEmpty || type == 'None' || type == 'Pattern') return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _lock == type) _codeFocus.requestFocus();
    });
  }

  late final _missing = missingDetails(widget.order);
  String _lock = kLockUnchecked;
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    _model.dispose();
    _imei.dispose();
    _code.dispose();
    _codeFocus.dispose();
    super.dispose();
  }

  void _save() {
    final model = _model.text.trim();
    final filled = widget.order.copyWith(
      model: model.isEmpty ? null : model,
      modelNotSure: model.isEmpty ? null : false,
      imei: _imei.text.trim().isEmpty ? null : normalizeImei(_imei.text),
      lockType: _missing.contains(MissingDetail.lock) ? _lock : null,
      lockValue: _missing.contains(MissingDetail.lock) && _lock != 'None'
          ? _code.text.trim()
          : null,
    );
    // The form's own rules for these boxes; the rest of the job is not
    // what this sheet is about.
    final errors = {
      for (final e in validateOrder(filled).errors.entries)
        if (e.key == 'imei' || e.key == 'lockValue') e.key: e.value,
    };
    if (errors.isNotEmpty) {
      setState(() => _errors = ruleTexts(context, errors));
      return;
    }
    Navigator.of(context).pop(filled);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InputSheet(
      title: Text(l10n.repFillTitle),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_missing.contains(MissingDetail.model)) ...[
            BigBox(
              controller: _model,
              child: TextField(
                key: const Key('fill-model'),
                controller: _model,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l10n.model),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (_missing.contains(MissingDetail.imei)) ...[
            CountAbove(
              box: _imei,
              most: maxDigitsFor('imei'),
              help: l10n.imeiOffPhoneHint,
              name: 'IMEI',
              child: BigBox(
                controller: _imei,
                child: TextField(
                  key: const Key('fill-imei'),
                  controller: _imei,
                  keyboardType: TextInputType.number,
                  inputFormatters: inputRuleFor('imei'),
                  maxLength: maxDigitsFor('imei'),
                  buildCounter: noCounter,
                  decoration: InputDecoration(
                    label: const FieldLabel('IMEI'),
                    errorText: _errors['imei'],
                    suffixIcon: ImeiScanButton(
                      hint: l10n.imeiScanPointPhone,
                      onScanned: (first, _) => _imei.text = first,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (_missing.contains(MissingDetail.lock)) ...[
            Text(l10n.lock, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 6),
            PickRow(
              keyPrefix: 'fill-lock',
              // "None" stays here: it is the answer that there is no lock,
              // apart from "not checked yet".
              values: const [kLockUnchecked, 'None', ...kRepairLocks],
              typed: _lock,
              // [typed] is the lock picked, not a box.
              findBox: true,
              onPicked: (picked) {
                // Tapped again: back to not checked.
                final v = picked.isEmpty ? kLockUnchecked : picked;
                setState(() {
                  _lock = v;
                  _code.clear();
                });
                _toCode(v);
              },
            ),
            if (_lock == 'Pattern') ...[
              const SizedBox(height: 8),
              PatternLine(
                key: const Key('fill-pattern'),
                value: _code.text.trim(),
                onTap: () async {
                  final drawn = await drawPatternSheet(
                    context,
                    initial: _code.text,
                  );
                  if (drawn != null && mounted) {
                    setState(() => _code.text = drawn);
                  }
                },
              ),
            ] else if (_lock != 'None')
              BigBox(
                controller: _code,
                child: TextField(
                  key: const Key('fill-code'),
                  controller: _code,
                  focusNode: _codeFocus,
                  keyboardType: _lock == 'PIN' ? TextInputType.number : null,
                  decoration: InputDecoration(
                    labelText: _lock == kLockUnchecked
                        ? l10n.repCodeIfTold
                        : l10n.code,
                  ),
                ),
              ),
            if (_errors['lockValue'] case final e?)
              Text(
                e,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('fill-save'),
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// What else turned out to be wrong once the phone could be tested.
class FoundAfterCard extends StatelessWidget {
  const FoundAfterCard({
    super.key,
    required this.order,
    required this.messageOf,
  });

  final ServiceOrder order;

  /// The WhatsApp words for a job where it now stands.
  final String Function(BuildContext context, ServiceOrder order) messageOf;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      key: const Key('found-after'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HelpTitle(
              text: l10n.repFoundAfter,
              help: l10n.repFoundAfterNote,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
              size: 18,
              beside: true,
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              key: const Key('add-fault'),
              onPressed: () => _add(context),
              child: Text(l10n.repAddFault),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final repo = context.read<ServiceRepository>();
    final messenger = ScaffoldMessenger.of(context);
    final found = await showInputSheet<(List<String>, num)>(
      context: context,
      builder: (_) => _FaultSheet(order: order),
    );
    if (found == null || !context.mounted) return;
    final (faults, price) = found;
    // A new price is a question to the customer, so the job waits for the
    // answer; the same price just carries on.
    final asks = price > 0 && price != billCharge(order);
    final saved = await guardSave(
      context,
      () => repo.save(
        order.copyWith(
          complaints: [...order.complaints, ...faults],
          estimatedPrice: asks && order.finalPrice == null ? price : null,
          finalPrice: asks && order.finalPrice != null ? price : null,
          status: asks ? 'Awaiting Customer Approval' : null,
        ),
        opened: order,
      ),
    );
    if (saved == null || !context.mounted) return;
    final wa = asks
        ? whatsAppUri(saved.customerPhone, messageOf(context, saved))
        : null;
    messenger.showSnackBar(
      SnackBar(
        // Goes away by itself, button or not (R-13).
        persist: false,
        content: Text(context.l10n.repFaultAdded),
        action: wa == null
            ? null
            : SnackBarAction(
                label: context.l10n.repAskCustomer,
                onPressed: () =>
                    launchUrl(wa, mode: LaunchMode.externalApplication),
              ),
      ),
    );
  }
}

class _FaultSheet extends StatefulWidget {
  const _FaultSheet({required this.order});

  final ServiceOrder order;

  @override
  State<_FaultSheet> createState() => _FaultSheetState();
}

class _FaultSheetState extends State<_FaultSheet> {
  final _price = TextEditingController();
  final _picked = <String>[];
  bool _refused = false;

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final issues = [
      for (final c
          in context
              .watch<SettingsRepository>()
              .settings
              .list(OptionKind.complaintTypes)
              .values)
        if (!widget.order.complaints.contains(c)) c,
      for (final c in _picked) c,
    ];
    return InputSheet(
      title: Text(l10n.repAddFault),
      closable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToggleRow(
            keyPrefix: 'fault',
            values: issues.toSet().toList(),
            picked: _picked.toSet(),
            onToggle: (c, on) =>
                setState(() => on ? _picked.add(c) : _picked.remove(c)),
            onAdd: (c) {
              fileOption(context, OptionKind.complaintTypes, c);
              setState(() => _picked.add(c));
            },
          ),
          if (_refused && _picked.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.repPickFault,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          HelpAbove(
            title: l10n.repNewPrice,
            body: l10n.repPriceWaits,
            child: BigBox(
              controller: _price,
              child: TextField(
                key: const Key('fault-price'),
                controller: _price,
                keyboardType: moneyKeyboard,
                inputFormatters: moneyInput(),
                decoration: InputDecoration(
                  label: FieldLabel(l10n.repNewPrice),
                  hintText: '${billCharge(widget.order)}',
                  prefixIcon: const Icon(Icons.currency_rupee, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        FilledButton(
          key: const Key('fault-save'),
          onPressed: () {
            if (_picked.isEmpty) {
              setState(() => _refused = true);
              return;
            }
            Navigator.of(context)
                .pop((List.of(_picked), asAmount(_price.text)));
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
