import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'big_box.dart';
import '../../domain/common/address.dart';
import '../../l10n/l10n.dart';
import 'shop_ui.dart' show FieldLabel;

/// AN ADDRESS THE WAY EVERY APP ASKS FOR IT: LINE, CITY, PINCODE
///
/// Three boxes that read and write ONE text ([controller]), so every record
/// keeps the address as before. Setting [controller] from outside (a picked
/// customer) refills the boxes; typing in a box rewrites [controller].
/// The pincode box takes digits only, on the number keypad.
///
/// Keys: `<keyPrefix>-line`, `<keyPrefix>-city`, `<keyPrefix>-pincode`.
class AddressFields extends StatefulWidget {
  const AddressFields({
    this.roomy = false,
    super.key,
    required this.controller,
    this.keyPrefix = 'address',
    this.onChanged,
  });

  final TextEditingController controller;
  final String keyPrefix;

  /// Called after the text changed because a box was typed in.
  final VoidCallback? onChanged;

  /// More space between the boxes, and the names clear of them (Buy phone).
  final bool roomy;

  @override
  State<AddressFields> createState() => _AddressFieldsState();
}

class _AddressFieldsState extends State<AddressFields> {
  late final TextEditingController _line;
  late final TextEditingController _city;
  late final TextEditingController _pin;
  String _lastJoined = '';

  @override
  void initState() {
    super.initState();
    final parts = parseAddress(widget.controller.text);
    _line = TextEditingController(text: parts.line);
    _city = TextEditingController(text: parts.city);
    _pin = TextEditingController(text: parts.pincode);
    _lastJoined = widget.controller.text;
    widget.controller.addListener(_fromOutside);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_fromOutside);
    _line.dispose();
    _city.dispose();
    _pin.dispose();
    super.dispose();
  }

  /// The text was set from elsewhere: fill the boxes from it.
  void _fromOutside() {
    final text = widget.controller.text;
    if (text == _lastJoined) return;
    _lastJoined = text;
    final parts = parseAddress(text);
    _line.text = parts.line;
    _city.text = parts.city;
    _pin.text = parts.pincode;
  }

  void _typed() {
    final joined = joinAddress(
      line: _line.text,
      city: _city.text,
      pincode: _pin.text,
    );
    _lastJoined = joined;
    widget.controller.text = joined;
    widget.onChanged?.call();
    setState(() {});
  }

  InputDecoration _named(String name) => widget.roomy
      ? InputDecoration(label: FieldLabel(name, lift: true))
      : InputDecoration(labelText: name);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final k = widget.keyPrefix;
    final pin = _pin.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigBox(
          controller: _line,
          child: TextField(
            key: Key('$k-line'),
            controller: _line,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            keyboardType: TextInputType.streetAddress,
            decoration: _named(l10n.addressLineLabel),
            onChanged: (_) => _typed(),
          ),
        ),
        SizedBox(height: widget.roomy ? 24 : 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: BigBox(
                controller: _city,
                child: TextField(
                  key: Key('$k-city'),
                  controller: _city,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: _named(l10n.addressCityLabel),
                  onChanged: (_) => _typed(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: BigBox(
                controller: _pin,
                child: TextField(
                  key: Key('$k-pincode'),
                  controller: _pin,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: _named(l10n.addressPincodeLabel).copyWith(
                    counterText: '',
                    errorText: pin.isNotEmpty && !isValidPincode(pin)
                        ? l10n.addressPincodeBad
                        : null,
                  ),
                  onChanged: (_) => _typed(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
