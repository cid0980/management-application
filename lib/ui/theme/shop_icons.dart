import 'package:flutter/widgets.dart';

/// Icons the app's icon set (Solar) does not have.
///
/// Everything that opens WhatsApp shows the WhatsApp logo, never a message
/// icon, which stands for an enquiry or a chat (owner, 30 Dec 2026).
abstract final class ShopIcons {
  static const whatsapp = IconData(0xE900, fontFamily: 'ShopIcons');
}
