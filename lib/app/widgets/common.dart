import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Round icon button on a surface chip. Always has a spoken label.
class ShelpIconButton extends StatelessWidget {
  const ShelpIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: c.surface,
        foregroundColor: c.ink,
        minimumSize: const Size(kTouchTarget, kTouchTarget),
      ),
    );
  }
}

/// The large title row at the top of each tab.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.actions = const [],
    this.showLogo = false,
  });

  final String title;
  final List<Widget> actions;

  /// Shows the shelp logo in place of the title text.
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.l, Gap.l, Gap.s),
      child: Row(
        children: [
          Expanded(
            child: showLogo
                ? const Align(
                    alignment: Alignment.centerLeft,
                    child: ShelpLogo(height: 34),
                  )
                : Text(
                    title,
                    style: Theme.of(context).textTheme.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
          ),
          for (final action in actions)
            Padding(
              padding: const EdgeInsets.only(left: Gap.xs),
              child: action,
            ),
        ],
      ),
    );
  }
}

/// The shelp logo (mark and word), in the version made for the current
/// brightness.
class ShelpLogo extends StatelessWidget {
  const ShelpLogo({super.key, this.height = 34});

  final double height;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'shelp',
      image: true,
      child: Image.asset(
        dark ? 'assets/shelp-logo-on-dark.png' : 'assets/shelp-logo.png',
        height: height,
        cacheHeight: (height * MediaQuery.devicePixelRatioOf(context)).round(),
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// What a page shows when it has nothing yet: what it is for, and one action.
class EmptyPanel extends StatelessWidget {
  const EmptyPanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Gap.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: c.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: c.accent),
            ),
            const SizedBox(height: Gap.xl),
            Text(title, style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: Gap.s),
            Text(
              message,
              style: text.bodyMedium?.copyWith(color: c.muted),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: Gap.xl),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
