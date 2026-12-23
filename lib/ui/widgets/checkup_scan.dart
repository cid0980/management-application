import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../domain/checkup/checkup_code.dart';
import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../theme/form_look.dart';
import '../theme/green_white.dart';
import 'input_sheet.dart';
import 'scan_camera.dart';
import 'shop_sound.dart';

/// THE CHECKUP SCANNED OFF THE PHONE, ON SCREEN
///
/// Buy phone's Condition step and the hand-over page both open this: the
/// camera, then "Is this the right phone?" when there is a reason to ask.
/// What the answers fill is each page's own business (checkup_code.dart has
/// the rules).

/// The camera, until a checkup for this phone is read and accepted. Null
/// when it was closed.
Future<PhoneCheckup?> scanCheckup(
  BuildContext context, {
  required String brand,
  required String model,
  DateTime? now,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  while (true) {
    final checkup =
        await (debugScanCheckup?.call() ??
            openScanCamera<PhoneCheckup>(
              context,
              (_) => const _CheckupCamera(),
            ));
    if (checkup == null || !context.mounted) return null;
    final doubt = doubtAbout(
      checkup,
      brand: brand,
      model: model,
      now: now ?? DateTime.now(),
    );
    if (doubt == null) return checkup;
    final use = await showInputSheet<bool>(
      context: context,
      builder: (_) => _RightPhoneSheet(
        checkup: checkup,
        doubt: doubt,
        here: [brand.trim(), model.trim()].where((s) => s.isNotEmpty).join(' '),
      ),
    );
    if (use == true) return checkup;
    if (use == null || !context.mounted) return null;
  }
}

/// A test has no camera: it says here what one would have read.
@visibleForTesting
Future<PhoneCheckup?> Function()? debugScanCheckup;

class _CheckupCamera extends StatefulWidget {
  const _CheckupCamera();

  @override
  State<_CheckupCamera> createState() => _CheckupCameraState();
}

class _CheckupCameraState extends State<_CheckupCamera> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _done = false;

  /// Said under the frame once a wrong code was read; the camera goes on
  /// looking.
  String? _wrong;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue ?? '';
      if (raw.trim().isEmpty) continue;
      final checkup = PhoneCheckup.parse(raw);
      if (checkup != null) {
        _done = true;
        ShopSound.done();
        Navigator.of(context).pop(checkup);
        return;
      }
      final wrong = PhoneCheckup.kindOf(raw) == CodeKind.newer
          ? context.l10n.ckNewer
          : context.l10n.ckNotOne;
      if (wrong != _wrong) setState(() => _wrong = wrong);
    }
  }

  @override
  Widget build(BuildContext context) => ScanCamera(
    controller: _controller,
    onDetect: _onDetect,
    noCamera: context.l10n.ckNoCamera,
    title: _wrong ?? context.l10n.ckPoint,
  );
}

/// "today, 5:40 PM", or the day and the time.
String checkedWhen(BuildContext context, DateTime at, {DateTime? now}) {
  final words = MaterialLocalizations.of(context);
  final time = words.formatTimeOfDay(TimeOfDay.fromDateTime(at));
  return DateUtils.isSameDay(at, now ?? DateTime.now())
      ? context.l10n.ckTodayAt(time)
      : '${words.formatMediumDate(at)}, $time';
}

class _RightPhoneSheet extends StatelessWidget {
  const _RightPhoneSheet({
    required this.checkup,
    required this.doubt,
    required this.here,
  });

  final PhoneCheckup checkup;
  final CheckupDoubt doubt;

  /// The phone on the form.
  final String here;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final wrongKind = doubt == CheckupDoubt.otherKind;
    Widget row(String label, String name, [String? under]) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(fontSize: 13.5, color: context.look.inkMuted),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? '-' : name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (under != null)
                  Text(
                    under,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: context.look.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return InputSheet(
      key: const Key('checkup-right-phone'),
      title: Text(l10n.ckRightPhone),
      closable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            switch (doubt) {
              CheckupDoubt.otherKind => l10n.ckOtherKind,
              CheckupDoubt.otherName => l10n.ckOtherName,
              CheckupDoubt.old => l10n.ckOld,
            },
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: wrongKind ? context.shopColors.stop : null,
              fontWeight: wrongKind ? FontWeight.w600 : null,
            ),
          ),
          const SizedBox(height: 8),
          row(l10n.ckThisForm, here),
          Divider(height: 1, color: context.look.line),
          row(
            l10n.ckTheCheckup,
            checkup.name,
            l10n.ckChecked(checkedWhen(context, checkup.checkedAt)),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('checkup-again'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.ckAgain),
        ),
        FilledButton(
          key: const Key('checkup-use'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.ckUseIt),
        ),
      ],
    );
  }
}

/// "Scan checkup", over the checks it fills in; once scanned, whose checkup
/// it was, when, and what it found.
class CheckupCard extends StatelessWidget {
  const CheckupCard({
    super.key,
    required this.checkup,
    required this.counts,
    required this.onScan,
  });

  final PhoneCheckup? checkup;

  /// "14 passed", "1 not working"... in that order.
  final List<String> counts;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = checkup;
    if (done == null) {
      return Material(
        color: GreenWhite.soft,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          key: const Key('scan-checkup'),
          borderRadius: BorderRadius.circular(16),
          onTap: onScan,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
            child: Row(
              children: [
                const Icon(
                  SolarIconsOutline.qrCode,
                  size: 24,
                  color: GreenWhite.greenInk,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.ckScan,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: GreenWhite.greenInk,
                        ),
                      ),
                      Text(
                        l10n.ckScanHint,
                        style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.35,
                          color: GreenWhite.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  SolarIconsOutline.altArrowRight,
                  size: 18,
                  color: GreenWhite.greenInk,
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      key: const Key('checkup-strip'),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
      decoration: BoxDecoration(
        color: GreenWhite.night,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      done.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: GreenWhite.onNight,
                      ),
                    ),
                    Text(
                      l10n.ckChecked(checkedWhen(context, done.checkedAt)),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: GreenWhite.onNightMuted,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                key: const Key('scan-checkup'),
                style: TextButton.styleFrom(
                  foregroundColor: GreenWhite.nightGreen,
                  backgroundColor: Colors.transparent,
                  side: BorderSide.none,
                ),
                onPressed: onScan,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 96),
                  child: Text(l10n.ckAgain, textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
          if (counts.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              counts.join(' · '),
              key: const Key('checkup-counts'),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: GreenWhite.onNight,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The checks the checkup could not do, before going on without them. True:
/// a person looked and they are fine. False: go and check them.
Future<bool> askChecksLeft(BuildContext context, List<String> left) async {
  final answer = await showInputSheet<bool>(
    context: context,
    builder: (sheet) {
      final l10n = sheet.l10n;
      return InputSheet(
        key: const Key('checks-left'),
        title: Text(
          left.length == 1
              ? l10n.ckLeftTitleOne
              : l10n.ckLeftTitle(left.length),
        ),
        closable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.ckLeftBody, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 10),
            for (final name in left)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(
                      SolarIconsOutline.eye,
                      size: 18,
                      color: sheet.shopColors.wait,
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: Text(name)),
                  ],
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            key: const Key('checks-left-fine'),
            onPressed: () => Navigator.of(sheet).pop(true),
            child: Text(l10n.ckAllGood),
          ),
          FilledButton(
            key: const Key('checks-left-look'),
            onPressed: () => Navigator.of(sheet).pop(false),
            child: Text(l10n.ckLook),
          ),
        ],
      );
    },
  );
  return answer == true;
}

String phonePartLabel(BuildContext context, PhonePart part) {
  final l10n = context.l10n;
  return switch (part) {
    PhonePart.touch => l10n.ckPartTouch,
    PhonePart.frontCamera => l10n.ckPartFrontCamera,
    PhonePart.backCamera => l10n.ckPartBackCamera,
    PhonePart.flashlight => l10n.ckPartFlashlight,
    PhonePart.loudspeaker => l10n.ckPartSpeaker,
    PhonePart.earpiece => l10n.ckPartEarpiece,
    PhonePart.microphone => l10n.ckPartMic,
    PhonePart.wifi => l10n.ckPartWifi,
    PhonePart.bluetooth => l10n.ckPartBluetooth,
    PhonePart.mobileData => l10n.ckPartData,
    PhonePart.sim1 => l10n.ckPartSim1,
    PhonePart.sim2 => l10n.ckPartSim2,
    PhonePart.chargingPort => l10n.ckPartPort,
    PhonePart.unlock => l10n.ckPartUnlock,
    PhonePart.volumeButtons => l10n.ckPartVolume,
    PhonePart.powerButton => l10n.ckPartPower,
    PhonePart.muteSwitch => l10n.ckPartMute,
    PhonePart.proximity => l10n.ckPartProximity,
  };
}

String handOverTestLabel(BuildContext context, HandOverTest test) {
  final l10n = context.l10n;
  return switch (test) {
    HandOverTest.byHand => l10n.ckByHand,
    HandOverTest.cameras => l10n.ckTestCameras,
    HandOverTest.sound => l10n.ckTestSound,
    HandOverTest.wifiBluetooth => l10n.ckTestWifiBt,
    HandOverTest.sims => l10n.ckTestSims,
    HandOverTest.buttons => l10n.ckTestButtons,
    HandOverTest.touch ||
    HandOverTest.microphone ||
    HandOverTest.mobileData ||
    HandOverTest.charging ||
    HandOverTest.unlock ||
    HandOverTest.flashlight ||
    HandOverTest.proximity => phonePartLabel(context, test.parts.single),
  };
}
