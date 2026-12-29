/// WHERE THE CUSTOMER'S RATING PAGE IS, AND WHETHER IT IS UP
///
/// A rating link opens a small web page (hosting/rate.html), not the app:
/// the customer has no account and installs nothing. When the shop has not
/// typed a web address in Settings, links use the free address Firebase
/// gives the project (`https://<project>.web.app/`) — but that address only
/// answers once the page has been published there
/// (`firebase deploy --only hosting`, done once by whoever deploys).
///
/// So before a link to the free address goes out, the page is asked for
/// once: a link that leads nowhere is never sent. Once it answered, it is
/// not asked again while the app is open. An address the shop typed itself
/// is used as it is.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';

/// What asking the page found.
enum RatingPageState {
  up,

  /// The address answers, but the rating page is not on it yet.
  notPublished,

  /// No answer at all: most likely no internet just now.
  unreachable,
}

class RatingPageHost {
  const RatingPageHost();

  /// This app's Firebase project, or null when Firebase did not start.
  String? get projectId {
    try {
      if (Firebase.apps.isEmpty) return null;
      return Firebase.app().options.projectId;
    } catch (_) {
      return null;
    }
  }

  /// Whether the rating page answers at [address].
  Future<RatingPageState> check(String address) =>
      askPublicPage(address, 'rate/check', 'shop-rating-page');
}

/// THE CUSTOMER'S REPAIR STATUS PAGE (hosting/status.html), at the same
/// address as the rating page and asked for the same way before a link to
/// it goes out.
class StatusPageHost {
  const StatusPageHost();

  String? get projectId => const RatingPageHost().projectId;

  Future<RatingPageState> check(String address) =>
      askPublicPage(address, 'status/check', 'shop-status-page');
}

final Set<Uri> _up = {};

/// Whether [path] at [address] answers with the page that carries [mark].
Future<RatingPageState> askPublicPage(
  String address,
  String path,
  String mark,
) async {
  final base = Uri.tryParse(address.endsWith('/') ? address : '$address/');
  if (base == null || !base.hasScheme) return RatingPageState.notPublished;
  final page = base.resolve(path);
  if (_up.contains(page)) return RatingPageState.up;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
  try {
    final request = await client
        .getUrl(page)
        .timeout(const Duration(seconds: 8));
    final response = await request.close().timeout(const Duration(seconds: 8));
    final body = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 8));
    if (response.statusCode == 200 && body.contains(mark)) {
      _up.add(page);
      return RatingPageState.up;
    }
    return RatingPageState.notPublished;
  } on SocketException {
    return RatingPageState.unreachable;
  } on TimeoutException {
    return RatingPageState.unreachable;
  } on HttpException {
    return RatingPageState.unreachable;
  } catch (_) {
    return RatingPageState.notPublished;
  } finally {
    client.close(force: true);
  }
}
