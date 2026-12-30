/// AFTER SAVING (owner, 30 Dec 2026: look T2)
///
/// What the app does once something is saved: a repair, a bill, a phone
/// bought, a repair given back. Each step is off, asked, or done by itself.
/// The owner's choice for the whole shop, kept in the settings under
/// `afterSaving` as step name to choice name. A step never set works as the
/// app always did ([AfterStep.usual]).
library;

/// The four moments, each a tab on the settings page.
enum AfterWhen { repair, bill, bought, givenBack }

enum AfterDo {
  /// Not offered. It can still be done from the record's own page.
  off,

  /// A button for it once saved, as before.
  ask,

  /// Done without a tap.
  auto,
}

enum AfterStep {
  repairPrint(AfterWhen.repair),
  repairWhatsApp(AfterWhen.repair),

  /// Two parts of the WhatsApp message: in it or not, nothing to ask.
  repairLink(AfterWhen.repair, usual: AfterDo.auto, part: true),
  repairTerms(AfterWhen.repair, usual: AfterDo.off, part: true),
  billPrint(AfterWhen.bill),
  billWhatsApp(AfterWhen.bill),
  billShare(AfterWhen.bill),
  boughtLabel(AfterWhen.bought),
  boughtWhatsApp(AfterWhen.bought),
  boughtPaper(AfterWhen.bought),

  /// The bill of a repair given back, in place of [billPrint].
  backPrint(AfterWhen.givenBack),
  backRating(AfterWhen.givenBack, usual: AfterDo.off);

  const AfterStep(this.when, {this.usual = AfterDo.ask, this.part = false});

  final AfterWhen when;

  /// What a shop that never chose gets.
  final AfterDo usual;

  /// Words in a message, so on or off only.
  final bool part;

  List<AfterDo> get choices =>
      part ? const [AfterDo.off, AfterDo.auto] : AfterDo.values;
}

/// Reads the stored map; anything not known is left out, so it reads as
/// usual.
Map<AfterStep, AfterDo> afterSavingFrom(Object? stored) {
  if (stored is! Map) return const {};
  return {
    for (final s in AfterStep.values)
      for (final d in s.choices)
        if (stored[s.name] == d.name) s: d,
  };
}

Map<String, String> afterSavingToMap(Map<AfterStep, AfterDo> chosen) => {
  for (final e in chosen.entries) e.key.name: e.value.name,
};
