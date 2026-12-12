import 'package:flutter/material.dart';

import '../../data/photo_uploader.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import '../theme/app_theme.dart';

/// WHERE A PHOTO IS, IN THREE REAL STEPS
///
/// Making it smaller, uploading it, adding it to the record. A photo is only
/// about 120 KB, so on good internet the upload itself is over in a moment and
/// its percent jumps; the steps are what stay honest and visible: "Step 2 of 3
/// · Uploading 45%", with one ring that fills across all three.
///
/// **The ring keeps moving while a step has no count of its own.** Firebase
/// sends a photo this small in one piece, so it reports 0 bytes and then all
/// of them; before that the app also asks the server for the shop's next
/// photo number. The ring used to sit at 20% through all of it and then jump
/// to done, which read as stuck (owner's report, Dec 2026). Now each step
/// eases towards its own ceiling over the time it usually takes
/// ([photoCreep]), never past it, and a real count further on takes over at
/// once. It never goes backwards, and it never says a step is done before it
/// is: the ceiling of "Uploading" is below where "Adding it to the record"
/// starts.
int photoStep(PhotoStage stage) => switch (stage) {
  PhotoStage.shrinking => 1,
  PhotoStage.uploading => 2,
  PhotoStage.saving => 3,
};

/// 0–1 across the three steps, or null when nothing is known yet.
double? photoOverall(PhotoStage stage, double? fraction) => switch (stage) {
  PhotoStage.shrinking => 0.08,
  PhotoStage.uploading => 0.2 + 0.6 * (fraction ?? 0),
  PhotoStage.saving => 0.92,
};

/// Where the ring may ease to during [stage] while nothing new is known, and
/// how long it takes to get most of the way there.
({double ceiling, Duration over}) photoCreep(PhotoStage stage) =>
    switch (stage) {
      PhotoStage.shrinking => (
        ceiling: 0.18,
        over: const Duration(seconds: 6),
      ),
      PhotoStage.uploading => (
        ceiling: 0.78,
        over: const Duration(seconds: 20),
      ),
      PhotoStage.saving => (ceiling: 0.97, over: const Duration(seconds: 8)),
    };

String photoStageText(AppLocalizations l10n, PhotoStage stage, double? f) =>
    switch (stage) {
      PhotoStage.shrinking => l10n.photoShrinking,
      PhotoStage.uploading when f != null => l10n.photoUploading(
        (f * 100).round(),
      ),
      PhotoStage.uploading => l10n.photoUploadingStart,
      PhotoStage.saving => l10n.photoSavingToRecord,
    };

/// The one percent the ring shows: how far across all three steps.
int photoPercent(PhotoStage stage, double? fraction) =>
    ((photoOverall(stage, fraction) ?? 0) * 100).round();

/// What it is doing, in words only (the ring carries the number).
String photoStageWords(AppLocalizations l10n, PhotoStage stage) =>
    switch (stage) {
      PhotoStage.shrinking => l10n.photoShrinking,
      PhotoStage.uploading => l10n.photoUploadingStart,
      PhotoStage.saving => l10n.photoSavingToRecord,
    };

/// The ring, the step number and the words for one photo on its way. Used by
/// every place a photo is added.
class PhotoProgressBody extends StatelessWidget {
  const PhotoProgressBody({
    super.key,
    required this.stage,
    this.fraction,
    this.compact = true,
  });

  final PhotoStage stage;
  final double? fraction;

  /// Small (a strip tile) or roomy (a grid cell).
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final size = compact ? 44.0 : 56.0;
    final known = photoOverall(stage, fraction) ?? 0;
    final creep = photoCreep(stage);
    // With animations off the ring shows only what is known.
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      liveRegion: true,
      label:
          '${l10n.photoStep(photoStep(stage), 3)} · '
          '${photoStageText(l10n, stage, fraction)}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            // Eases towards this step's ceiling; a known value further on
            // wins (the max), so the ring never goes back.
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: still ? known : creep.ceiling),
              duration: still ? Duration.zero : creep.over,
              curve: Curves.easeOutCubic,
              builder: (_, v, _) {
                final shown = v > known ? v : known;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        value: shown,
                        backgroundColor: AppTheme.borderSubtle,
                      ),
                    ),
                    Text(
                      '${(shown * 100).round()}%',
                      key: const Key('photo-percent'),
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 11 : 13,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Text(
            photoStageWords(l10n, stage),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: compact ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
