import 'package:solar_icons/solar_icons.dart';
import 'package:flutter/material.dart';

import '../theme/form_look.dart';

import '../theme/app_theme.dart';

/// "What is this for?" — the pale-green box at the top of a Settings page.
///
/// One look tells the owner what the page changes and where it shows up,
/// before any switch or list. Colours come from [AppTheme], so it matches
/// the rest of the app.
class InfoBox extends StatelessWidget {
  const InfoBox({
    super.key,
    required this.title,
    required this.body,
    this.extra,
    this.example,
  });

  final String title;
  final String body;

  /// A second paragraph, when one sentence is not enough.
  final String? extra;

  /// A worked example, shown in a slightly stronger colour.
  final String? example;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: context.look.soft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                SolarIconsOutline.lightbulb,
                size: 20,
                color: context.look.accentInk,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.text,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.text,
              height: 1.35,
            ),
          ),
          if (extra != null) ...[
            const SizedBox(height: 6),
            Text(
              extra!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.text,
                height: 1.35,
              ),
            ),
          ],
          if (example != null) ...[
            const SizedBox(height: 8),
            Text(
              example!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.look.accentInk,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
