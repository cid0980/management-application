import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'big_box.dart';
import '../../data/text_reading/text_reader.dart';
import '../../domain/customers/aadhaar_text.dart';
import '../../domain/customers/customer.dart' show kIdTypes;
import '../../domain/customers/id_card_text.dart';
import '../../domain/customers/id_proof.dart';
import '../../l10n/l10n.dart';
import '../../l10n/rule_messages.dart';
import '../../l10n/value_labels.dart';
import 'field_help.dart';
import 'input_sheet.dart' show PickSheet, confirmSheet, showInputSheet;
import 'shop_ui.dart';
import '../theme/label_above_border.dart' show boxIcon;

/// AN ID PROOF: WHICH CARD, THEN ITS NUMBER
///
/// Reads and writes ONE text ([controller], "Aadhaar 123456789012"), the way
/// every record keeps it, but asks for it in one box (look B, owner,
/// 2026-12-19): the kind of card at its start, a tap opens the list of them,
/// and its number beside it. The number box takes what that card can have:
/// Aadhaar is twelve digits on the number pad and nothing else; PAN is
/// capital letters and digits; "Other" is free.
///
/// For an Aadhaar, PAN, voter ID or driving licence the camera can read the
/// card (front, then back; a PAN has only a front) and hand the name, birth
/// date, parent and address to [onScanned] after the person has checked them.
/// The number is the dependable part; the rest depends on the card's layout.
///
/// Keys: `<keyPrefix>-type` opens the kinds, `<keyPrefix>-type-<kind>` for
/// each of them, `<keyPrefix>` for the
/// number box, `<keyPrefix>-scan` for the camera button.
class IdProofField extends StatefulWidget {
  const IdProofField({
    super.key,
    required this.controller,
    this.keyPrefix = 'id-proof',
    this.errorText,
    this.onScanned,
    this.readCard,
    this.readCardFromGallery,
    this.savedTo,
    this.helpInside = true,
  });

  final TextEditingController controller;
  final String keyPrefix;

  /// A problem the form found (an ID needed and missing).
  final String? errorText;

  /// The checked details of a scanned card (its `type` says which kind). Null:
  /// no camera button.
  final ValueChanged<AadhaarDetails>? onScanned;

  /// False where the form puts the (i) beside its own heading.
  final bool helpInside;

  /// Reads one photo's text; the phone camera unless a test gives its own.
  final Future<String?> Function()? readCard;

  /// Reads the text of a photo picked from the gallery; the phone's gallery
  /// unless a test gives its own. Offered beside the camera on each side.
  final Future<String?> Function()? readCardFromGallery;

  /// Behind the check screen's (i): where the scanned details are
  /// saved ("When you save the purchase, ...").
  final String? savedTo;

  @override
  State<IdProofField> createState() => _IdProofFieldState();
}

class _IdProofFieldState extends State<IdProofField> {
  final _number = TextEditingController();
  String _type = '';
  String _written = '';
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    _readFromOutside();
    widget.controller.addListener(_outsideChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_outsideChanged);
    _number.dispose();
    super.dispose();
  }

  void _outsideChanged() {
    if (widget.controller.text == _written) return;
    setState(_readFromOutside);
  }

  void _readFromOutside() {
    final s = splitIdProof(widget.controller.text, kIdTypes);
    _type = s.type;
    _number.text = s.number;
    _written = widget.controller.text;
    _touched = false;
  }

  void _write() {
    final text = joinIdProof(_type, _number.text);
    _written = text;
    if (widget.controller.text != text) widget.controller.text = text;
  }

  void _pickType(String t) {
    setState(() {
      _type = t == _type ? '' : t;
      _number.text = cleanIdNumber(_type, _number.text);
      _touched = true;
    });
    _write();
  }

  /// The kinds of card, from the bottom. The ticked one tapped again clears
  /// it, as tapping a picked pill did.
  Future<void> _askType() async {
    final l10n = context.l10n;
    final picked = await showInputSheet<String>(
      context: context,
      builder: (sheet) => PickSheet(
        title: Text(l10n.idTypeLabel),
        children: [
          for (final t in kIdTypes)
            ListTile(
              key: Key('${widget.keyPrefix}-type-$t'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              title: Text(shopValue(sheet, t)),
              selected: t == _type,
              trailing: t == _type
                  ? const Icon(SolarIconsOutline.checkCircle, size: 22)
                  : null,
              onTap: () => Navigator.of(sheet).pop(t),
            ),
        ],
      ),
    );
    if (picked != null && mounted) _pickType(picked);
  }

  /// The kind of card at the start of the number box.
  Widget _kind(BuildContext context, double width) {
    final scheme = Theme.of(context).colorScheme;
    // Short words here, so a whole licence number fits beside them; the
    // list has the full names.
    final name = switch (_type) {
      '' => context.l10n.idTypeShort,
      'Driving License' => context.l10n.idLicenceShort,
      final t => shopValue(context, t),
    };
    return Semantics(
      button: true,
      label: context.l10n.idTypeLabel,
      child: InkWell(
        key: Key('${widget.keyPrefix}-type'),
        borderRadius: BorderRadius.circular(14),
        onTap: _askType,
        child: ConstrainedBox(
          // The number keeps the bigger half of the box.
          constraints: BoxConstraints(maxWidth: width * 0.42, minHeight: 46),
          child: Padding(
            padding: const EdgeInsets.only(left: 14, right: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  SolarIconsOutline.altArrowDown,
                  size: 16,
                  color: scheme.onSurface,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 1,
                  height: 24,
                  child: ColoredBox(color: scheme.outlineVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _cardName(String type) {
    final l10n = context.l10n;
    return switch (type) {
      kPan => l10n.idScanCardPan,
      'Voter ID' => l10n.idScanCardVoter,
      'Driving License' => l10n.idScanCardLicence,
      _ => l10n.idScanCardAadhaar,
    };
  }

  /// A gallery photo can be read where the phone reads text, or where a
  /// test gives its own reader.
  bool get _canUseGallery => widget.readCardFromGallery != null || canReadText;

  Future<void> _scan() async {
    final read = widget.readCard ?? readTextWithCamera;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (widget.readCard == null && !canReadText) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.idScanPhoneOnly)));
      return;
    }
    final type = _type;
    final front = await _askAndRead(
      l10n.idScanFrontOf(_cardName(type)),
      read,
      canSkip: false,
    );
    if (front == null || !mounted) return;
    String? back = '';
    if (idHasBackToRead(type)) {
      back = await _askAndRead(l10n.idScanBack, read, canSkip: true);
      if (!mounted) return;
    }
    final found = parseIdCard(type, front: front, back: back ?? '');
    if (found.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.idScanNothing)));
      return;
    }
    // Nothing closes it by accident (owner, 2026-12-17): no tap outside,
    // no swipe down, and Back or Cancel asks before the details are lost.
    final checked = await showModalBottomSheet<AadhaarDetails>(
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => _ScanReview(
        keyPrefix: widget.keyPrefix,
        found: found,
        savedTo: widget.savedTo,
      ),
    );
    if (checked == null || !mounted) return;
    setState(() {
      _type = checked.type;
      _number.text = cleanIdNumber(checked.type, checked.number);
      _touched = true;
    });
    _write();
    widget.onScanned?.call(checked);
  }

  /// A short question, then the camera. Null when the person said no.
  Future<String?> _askAndRead(
    String question,
    Future<String?> Function() read, {
    required bool canSkip,
  }) async {
    final l10n = context.l10n;
    final gallery = _canUseGallery;
    // 'camera', 'gallery', or 'no' / null for Skip or Cancel.
    final go = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(question, style: Theme.of(ctx).textTheme.titleMedium),
              const SizedBox(height: 14),
              FilledButton.icon(
                key: Key('${widget.keyPrefix}-scan-go'),
                onPressed: () => Navigator.pop(ctx, 'camera'),
                icon: const Icon(SolarIconsOutline.camera),
                label: Text(l10n.idScanButton),
              ),
              if (gallery) ...[
                const SizedBox(height: 8),
                // A card photographed earlier, or sent on WhatsApp.
                OutlinedButton.icon(
                  key: Key('${widget.keyPrefix}-scan-gallery'),
                  onPressed: () => Navigator.pop(ctx, 'gallery'),
                  icon: const Icon(SolarIconsOutline.gallery),
                  label: Text(l10n.photoChoose),
                ),
              ],
              TextButton(
                key: Key('${widget.keyPrefix}-scan-skip'),
                onPressed: () => Navigator.pop(ctx, 'no'),
                child: Text(canSkip ? l10n.idScanSkipBack : l10n.cancel),
              ),
            ],
          ),
        ),
      ),
    );
    if (go != 'camera' && go != 'gallery') return canSkip ? '' : null;
    final reader = go == 'gallery'
        ? (widget.readCardFromGallery ?? readTextFromGallery)
        : read;
    return await reader() ?? (canSkip ? '' : null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    final numeric = idIsNumeric(_type);
    final problem = _touched ? idNumberProblem(_type, _number.text) : null;
    final shownError =
        widget.errorText ??
        (problem == null ? null : ruleText(context, problem));
    final canScan =
        widget.onScanned != null &&
        idCanBeRead(_type) &&
        // The preview on a computer cannot read a card; the icon is there so
        // the form looks as it does on the phone, and a tap says why.
        (widget.readCard != null || canReadText || kIsWeb);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BigBox(
              controller: _number,
              child: TextField(
                key: Key(k),
                controller: _number,
                textInputAction: TextInputAction.next,
                keyboardType: numeric
                    ? TextInputType.number
                    : TextInputType.text,
                textCapitalization: _type == kPan || _type == 'Voter ID'
                    ? TextCapitalization.characters
                    : TextCapitalization.none,
                inputFormatters: [
                  if (numeric) FilteringTextInputFormatter.digitsOnly,
                  _IdFormatter(() => _type),
                ],
                maxLength: idMaxLength(_type),
                // "12/12" only while it is being typed and is not full yet
                // (owner, 2026-12-21: it stayed on screen for good).
                buildCounter: idCounter,
                onChanged: (_) {
                  setState(() => _touched = true);
                  _write();
                },
                decoration: InputDecoration(
                  label: FieldLabel(
                    l10n.idNumberLabel,
                    lift: !widget.helpInside,
                  ),
                  prefixIconConstraints: const BoxConstraints(minHeight: 48),
                  prefixIcon: boxIcon(_kind(context, width)),
                  errorText: shownError,
                  suffixIcon: !canScan && !widget.helpInside
                      ? null
                      : boxIcon(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (canScan)
                                IconButton(
                                  key: Key('$k-scan'),
                                  tooltip: l10n.idScanButton,
                                  constraints: const BoxConstraints.tightFor(
                                    width: 36,
                                    height: 36,
                                  ),
                                  padding: EdgeInsets.zero,
                                  style: IconButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: Icon(
                                    SolarIconsOutline.scanner_2,
                                    size: 22,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                  ),
                                  onPressed: _scan,
                                ),
                              if (widget.helpInside)
                                HelpButton(
                                  title: l10n.idNumberLabel,
                                  body: l10n.helpIdNumber,
                                ),
                              const SizedBox(width: 6),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Cuts what is typed or pasted down to what the chosen card can hold.
class _IdFormatter extends TextInputFormatter {
  _IdFormatter(this.type);
  final String Function() type;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue now,
  ) {
    final t = type();
    if (t != kAadhaar &&
        t != kPan &&
        t != 'Driving License' &&
        t != 'Voter ID') {
      return now;
    }
    final clean = cleanIdNumber(t, now.text);
    if (clean == now.text) return now;
    return TextEditingValue(
      text: clean,
      selection: TextSelection.collapsed(offset: clean.length),
    );
  }
}

/// What the camera read, as boxes to correct before it is kept.
class _ScanReview extends StatefulWidget {
  const _ScanReview({
    required this.keyPrefix,
    required this.found,
    this.savedTo,
  });

  final String keyPrefix;
  final AadhaarDetails found;
  final String? savedTo;

  @override
  State<_ScanReview> createState() => _ScanReviewState();
}

class _ScanReviewState extends State<_ScanReview> {
  late final _name = TextEditingController(text: widget.found.name);
  late final _dob = TextEditingController(text: widget.found.dob);
  late final _gender = TextEditingController(text: widget.found.gender);
  late final _relative = TextEditingController(text: widget.found.relative);
  late final _address = TextEditingController(text: widget.found.address);
  late final _number = TextEditingController(text: widget.found.number);
  late final _pincode = TextEditingController(text: widget.found.pincode);
  bool _leaving = false;

  @override
  void dispose() {
    for (final c in [
      _name,
      _dob,
      _gender,
      _relative,
      _address,
      _number,
      _pincode,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Back or Cancel: the scanned details are thrown away only on a yes.
  Future<void> _askToLeave() async {
    if (_leaving) return;
    _leaving = true;
    final l10n = context.l10n;
    final sure = await confirmSheet(
      context,
      title: l10n.idScanDiscardTitle,
      body: l10n.idScanDiscardBody,
      yes: l10n.idScanDiscardYes,
      no: l10n.keepEditing,
      yesKey: Key('${widget.keyPrefix}-scan-discard'),
    );
    _leaving = false;
    if (sure && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    final type = widget.found.type;
    Widget box(
      String key,
      TextEditingController c,
      String label, {
      int lines = 1,
    }) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BigBox(
        controller: c,
        lines: lines,
        child: TextField(
          key: Key('$k-scan-$key'),
          controller: c,
          minLines: 1,
          maxLines: lines,
          decoration: InputDecoration(labelText: label),
        ),
      ),
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _askToLeave();
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          children: [
            // What to do here, and where it is saved, behind the (i) (owner,
            // 2026-12-29).
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.idScanTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                HelpButton(
                  key: Key('$k-scan-help'),
                  title: l10n.idScanTitle,
                  body: [l10n.idScanHint, ?widget.savedTo].join('\n\n'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            box('name', _name, l10n.name),
            box('dob', _dob, l10n.idScanDob),
            // PAN and driving licences have no gender line; Aadhaar and voter
            // ID do.
            if (type == kAadhaar || type == 'Voter ID')
              box('gender', _gender, l10n.idScanGender),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: BigBox(
                controller: _number,
                child: TextField(
                  key: Key('$k-scan-number'),
                  controller: _number,
                  keyboardType: idIsNumeric(type)
                      ? TextInputType.number
                      : TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: idMaxLength(type),
                  buildCounter: idCounter,
                  inputFormatters: [
                    if (idIsNumeric(type))
                      FilteringTextInputFormatter.digitsOnly,
                    _IdFormatter(() => type),
                  ],
                  decoration: InputDecoration(labelText: l10n.idNumberLabel),
                ),
              ),
            ),
            box('relative', _relative, l10n.idScanRelative),
            box('address', _address, l10n.idScanAddress, lines: 4),
            if (type == kAadhaar || widget.found.pincode.isNotEmpty)
              box('pincode', _pincode, l10n.idScanPincode),
            FilledButton(
              key: Key('$k-scan-use'),
              onPressed: () => Navigator.pop(
                context,
                widget.found.copyWith(
                  name: _name.text.trim(),
                  dob: _dob.text.trim(),
                  gender: _gender.text.trim(),
                  number: _number.text.trim(),
                  relative: _relative.text.trim(),
                  address: _address.text.trim(),
                  pincode: _pincode.text.trim(),
                ),
              ),
              child: Text(l10n.idScanUse),
            ),
            TextButton(
              key: Key('$k-scan-cancel'),
              onPressed: _askToLeave,
              child: Text(l10n.cancel),
            ),
          ],
        ),
      ),
    );
  }
}

/// The letter count under an ID number box: while it is typed in and not
/// yet full, and nothing otherwise.
Widget? idCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => !isFocused || maxLength == null || currentLength >= maxLength
    ? null
    : Text(
        '$currentLength/$maxLength',
        style: Theme.of(context).textTheme.bodySmall,
      );
