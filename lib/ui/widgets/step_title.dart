import 'package:flutter/material.dart';

import '../theme/form_look.dart';
import 'field_help.dart' show HelpButton;
import '../theme/green_white.dart';

/// The heading of one part of a step: a small picture on a grey tile, and
/// the question in plain words. The same in Buy phone, Repair and Sales
/// (owner's drawing, 2026-12-29).
class StepTitle extends StatelessWidget {
  const StepTitle({
    super.key,
    required this.icon,
    required this.title,
    this.help,
    this.helpTitle,
    this.required = false,
    this.count,
  });

  final IconData icon;
  final String title;
  final String? help;

  /// The bubble's own title; [title] when left out.
  final String? helpTitle;

  /// How far along, small and grey at the right end ("2 of 6").
  final String? count;

  /// A red * after the words.
  final bool required;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: context.look.track,
            borderRadius: BorderRadius.circular(10),
            border: Border.fromBorderSide(BorderSide(color: GreenWhite.edge)),
          ),
          child: Icon(icon, size: 18, color: context.look.ink),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                if (required)
                  TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              height: 1.25,
              color: context.look.ink,
            ),
          ),
        ),
        if (count case final n?)
          Text(
            n,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: context.look.inkMuted,
            ),
          ),
        if (help != null) ...[
          HelpButton(title: helpTitle ?? title, body: help!, size: 18),
          // In line with the marks beside the boxes.
          const SizedBox(width: 6),
        ],
      ],
    ),
  );
}
