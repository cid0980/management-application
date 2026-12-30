import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../../widgets/issue_picker.dart';

import '../../../domain/inventory/second_hand_device.dart';
import '../../../domain/inventory/stock_repair.dart';
import '../../../l10n/l10n.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/input_sheet.dart';
import '../../widgets/shop_ui.dart';
import '../service/technician_picker.dart';

/// What the shop's own phone goes to the bench with.
class StockRepairRequest {
  const StockRepairRequest({
    required this.complaints,
    required this.technicianUid,
    required this.technician,
    required this.promisedAt,
    this.outsideBy = '',
  });

  final List<String> complaints;
  final String technicianUid;
  final String technician;
  final DateTime promisedAt;

  /// The outside labour person doing it, when picked instead of staff.
  final String outsideBy;

  /// Kept in Buy phone's draft until the phone is saved.
  Map<String, Object?> toMap() => {
    'complaints': complaints,
    'technicianUid': technicianUid,
    'technician': technician,
    'promisedAt': promisedAt.toIso8601String(),
    'outsideBy': outsideBy,
  };

  /// Null when [raw] is no request, or its day has gone by: asked again.
  static StockRepairRequest? from(Object? raw) {
    if (raw is! Map) return null;
    final by = DateTime.tryParse('${raw['promisedAt'] ?? ''}');
    final what = raw['complaints'];
    if (by == null || by.isBefore(DateTime.now())) return null;
    if (what is! Iterable || what.isEmpty) return null;
    return StockRepairRequest(
      complaints: [for (final c in what) '$c'],
      technicianUid: '${raw['technicianUid'] ?? ''}',
      technician: '${raw['technician'] ?? ''}',
      promisedAt: by,
      outsideBy: '${raw['outsideBy'] ?? ''}',
    );
  }
}

/// SEND THE SHOP'S PHONE TO REPAIR
///
/// Taps only: what is wrong (the shop's complaint list), who fixes it, and
/// by when. The phone becomes a job in Repairs, where the technician is told
/// and the checklist is ticked like any other job.
///
/// Given the phone, what was found wrong when it was bought (the Condition
/// step's faults that are on the shop's complaint list, or bought dead)
/// starts ticked, so it is not ticked a second time.
class SendToRepairSheet extends StatefulWidget {
  const SendToRepairSheet({
    super.key,
    this.device,
    this.start,
    this.sendsNow = true,
  });

  final SecondHandDevice? device;

  /// What was picked before, opened again to change it.
  final StockRepairRequest? start;

  /// False in Buy phone: the phone goes to repair once it is saved, so the
  /// button says Done.
  final bool sendsNow;

  @override
  State<SendToRepairSheet> createState() => _SendToRepairSheetState();
}

class _SendToRepairSheetState extends State<SendToRepairSheet> {
  late var _picked =
      widget.start?.complaints ??
      (widget.device == null
          ? <String>[]
          : complaintsFromPurchase(widget.device!));
  // Whoever is signed in, until somebody else is picked.
  late String _techUid =
      widget.start?.technicianUid ?? signedInPerson(context).uid;
  late String _tech = widget.start?.technician ?? signedInPerson(context).name;
  late DateTime _promised = widget.start?.promisedAt ?? _tomorrowAt6();
  late String _outsideBy = widget.start?.outsideBy ?? '';
  String? _error;

  static DateTime _tomorrowAt6() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 18);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    return InputSheet(
      title: Text(l10n.sendToRepairTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldLabel(l10n.sendToRepairWhat, required: true),
          const SizedBox(height: 6),
          // The shared issue picker: a find box over the shop's long list,
          // the same as on Take in a repair and Repair done (owner,
          // 2026-12-16: no long list without a search).
          IssuePicker(
            keyPrefix: 'stock-complaint',
            picked: _picked,
            error: _error,
            onChanged: (v) => setState(() {
              _picked = v;
              _error = null;
            }),
          ),
          const SizedBox(height: 12),
          TechnicianPicker(
            key: const Key('stock-technician'),
            uid: _techUid,
            name: _tech,
            onPicked: (uid, name) => setState(() {
              _techUid = uid;
              _tech = name;
            }),
            // Outside labour can take the shop's phone too.
            outsideBy: _outsideBy,
            onOutsidePicked: (name) => setState(() => _outsideBy = name),
          ),
          const SizedBox(height: 12),
          DayTimeField(
            label: FieldLabel(l10n.sendToRepairBy, required: true),
            fieldKey: 'stock-promised',
            value: _promised,
            onPicked: (d) => setState(() => _promised = d),
            first: DateTime(now.year, now.month, now.day),
            last: DateTime(now.year + 1),
          ),
        ],
      ),
      actions: [
        FilledButton.icon(
          key: const Key('stock-send'),
          onPressed: () {
            if (_picked.isEmpty) {
              setState(() => _error = l10n.sendToRepairNeedWhat);
              return;
            }
            Navigator.of(context).pop(
              StockRepairRequest(
                complaints: List.of(_picked),
                technicianUid: _techUid,
                technician: _tech,
                promisedAt: _promised,
                // A staff member picked after an outside person wins.
                outsideBy: _tech.isEmpty ? _outsideBy : '',
              ),
            );
          },
          icon: Icon(
            widget.sendsNow
                ? SolarIconsOutline.sledgehammer
                : SolarIconsOutline.checkCircle,
          ),
          label: Text(widget.sendsNow ? l10n.sendToRepairSave : l10n.done),
        ),
      ],
    );
  }
}
