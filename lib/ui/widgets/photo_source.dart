import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:solar_icons/solar_icons.dart';

import '../../l10n/l10n.dart';

/// CAMERA OR GALLERY, EVERYWHERE A PHOTO IS TAKEN (owner, 2026-12-19:
/// "Need upload pic from mobile everywhere we use the camera")
///
/// The one place the app asks where a photo comes from. Every photo place
/// (photo strips, the Buy phone form's slots, ID photos, the numbers read
/// off a sticker) goes through [pickPhotoSource]; the app's own camera
/// (shots_camera.dart) picks from the gallery with [pickGalleryPhotos]. Only
/// the seller's live photo on the Buy phone form is camera-only.

/// Camera or gallery: true for the camera, null when the person closed it.
///
/// [many] above 1 says the gallery takes several at once ("Choose photos
/// from gallery (up to 10)"): only pass it where the caller then picks
/// several.
Future<bool?> pickPhotoSource(BuildContext context, {int many = 1}) {
  final l10n = context.l10n;
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              key: const Key('photo-take'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(sheet).pop(true),
              icon: const Icon(SolarIconsOutline.camera),
              label: Text(l10n.photoTake),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              key: const Key('photo-choose'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => Navigator.of(sheet).pop(false),
              icon: const Icon(SolarIconsOutline.gallery),
              label: Text(
                many > 1 ? l10n.photoChooseMany(many) : l10n.photoChoose,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Up to [limit] photos from the phone's gallery: several ticked at once
/// when [limit] is 2 or more, one when it is 1. Empty when the person backed
/// out. The same size and quality as every other photo the app sends; each
/// is still shrunk to a JPEG under the shop's limit before it goes up
/// (shop_photos.dart).
Future<List<XFile>> pickGalleryPhotos({required int limit}) async {
  if (limit < 1) return const [];
  final picker = ImagePicker();
  if (limit == 1) {
    final one = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 75,
    );
    return one == null ? const [] : [one];
  }
  final many = await picker.pickMultiImage(
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 75,
    limit: limit,
  );
  // Some older phones' galleries ignore the limit: the first ones count.
  return many.take(limit).toList();
}
