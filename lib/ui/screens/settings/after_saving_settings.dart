import 'package:flutter/material.dart';

import 'settings_look.dart';
import '../../widgets/page_top.dart';

import 'package:provider/provider.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../../data/settings_repository.dart';
import '../../../domain/settings/after_saving.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/l10n.dart';
import '../../../l10n/rule_messages.dart';
import '../../theme/shop_icons.dart';
import '../../widgets/segment_bar.dart';

/// Settings › The app › After saving (look T2, owner, 30 Dec 2026): a tab
/// for each thing saved, and each step off, asked or done by itself. Kept as
/// it is tapped, for the whole shop.
class AfterSavingSection extends StatefulWidget {
  const AfterSavingSection({super.key});

  @override
  State<AfterSavingSection> createState() => _AfterSavingSectionState();
}

class _AfterSavingSectionState extends State<AfterSavingSection> {
  AfterWhen _when = AfterWhen.repair;

  Future<void> _set(AfterStep step, AfterDo value) async {
    final messenger = ScaffoldMessenger.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final result = await context.read<SettingsRepository>().setAfterSaving(
      step,
      value,
    );
    if (result.ok) return;
    messenger.showSnackBar(
      SnackBar(content: Text(ruleTextIn(lang, result.error!))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final settings = context.watch<SettingsRepository>().settings;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageTop(),
        LineTabs(
          tabs: [
            for (final w in AfterWhen.values)
              (
                key: Key('after-tab-${w.name}'),
                label: switch (w) {
                  AfterWhen.repair => l10n.afterTabRepair,
                  AfterWhen.bill => l10n.afterTabBill,
                  AfterWhen.bought => l10n.afterTabBought,
                  AfterWhen.givenBack => l10n.afterTabBack,
                },
                count: null,
                on: w == _when,
                tap: () => setState(() => _when = w),
              ),
          ],
        ),
        for (final step in AfterStep.values)
          if (step.when == _when)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: kRowLine,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      LineIcon(_icon(step)),
                      const SizedBox(width: 12),
                      Expanded(child: Text(_name(l10n, step), style: kRowName)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SegmentBar<AfterDo>(
                    key: Key('after-${step.name}'),
                    values: step.choices,
                    selected: settings.afterDo(step),
                    labelOf: (v) => switch (v) {
                      AfterDo.off => l10n.gstOff,
                      AfterDo.ask => l10n.afterAsk,
                      AfterDo.auto => step.part ? l10n.afterOn : l10n.afterAuto,
                    },
                    keyOf: (v) => Key('after-${step.name}-${v.name}'),
                    onPicked: (v) => _set(step, v),
                  ),
                ],
              ),
            ),
      ],
    );
  }
}

IconData _icon(AfterStep step) => switch (step) {
  AfterStep.repairPrint ||
  AfterStep.billPrint ||
  AfterStep.backPrint => SolarIconsOutline.printer,
  AfterStep.repairWhatsApp ||
  AfterStep.billWhatsApp ||
  AfterStep.boughtWhatsApp => ShopIcons.whatsapp,
  AfterStep.repairLink => SolarIconsOutline.link,
  AfterStep.repairTerms ||
  AfterStep.boughtPaper => SolarIconsOutline.documentText,
  AfterStep.billShare => SolarIconsOutline.share,
  AfterStep.boughtLabel => SolarIconsOutline.tag,
  AfterStep.backRating => SolarIconsOutline.star,
};

String _name(AppLocalizations l10n, AfterStep step) => switch (step) {
  AfterStep.repairPrint => l10n.printJobCard,
  AfterStep.repairWhatsApp => l10n.repairsAfterSaveWhatsApp,
  AfterStep.repairLink => l10n.afterLink,
  AfterStep.repairTerms => l10n.afterTerms,
  AfterStep.billPrint || AfterStep.backPrint => l10n.printInvoice,
  AfterStep.billWhatsApp => l10n.billsDoneThanks,
  AfterStep.billShare => l10n.billsDoneShare,
  AfterStep.boughtLabel => l10n.afterLabel,
  AfterStep.boughtWhatsApp => l10n.afterSeller,
  AfterStep.boughtPaper => l10n.printDeclaration,
  AfterStep.backRating => l10n.askForRating,
};
