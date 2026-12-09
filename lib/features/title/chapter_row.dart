import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../sources/api/models.dart';

/// One chapter in a list: its number, upload date, and whether it is read,
/// locked or where the user stopped.
class ChapterRow extends StatelessWidget {
  const ChapterRow({
    super.key,
    required this.chapter,
    this.read = false,
    this.current = false,
    this.onTap,
  });

  final ChapterInfo chapter;
  final bool read;

  /// The chapter the user stopped in.
  final bool current;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    final date = chapter.uploadedAt?.toLocal();
    final faded = read && !current;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: kTouchTarget),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.line)),
        ),
        padding: const EdgeInsets.symmetric(vertical: Gap.s),
        child: Row(
          children: [
            Expanded(
              child: Text(
                chapter.numberText,
                style: text.labelLarge?.copyWith(
                  color: current ? c.accent : (faded ? c.muted : null),
                ),
              ),
            ),
            if (date != null)
              Text(
                '${date.year}-${_two(date.month)}-${_two(date.day)}',
                style: text.bodySmall?.copyWith(color: c.muted),
              ),
            if (chapter.locked) ...[
              const SizedBox(width: Gap.s),
              Icon(
                Icons.lock_outline,
                size: 18,
                color: c.muted,
                semanticLabel: 'Locked',
              ),
            ] else if (read) ...[
              const SizedBox(width: Gap.s),
              Icon(
                Icons.check,
                size: 18,
                color: c.muted,
                semanticLabel: 'Read',
              ),
            ],
          ],
        ),
      ),
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
