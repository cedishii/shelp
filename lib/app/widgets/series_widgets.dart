import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../sources/api/exceptions.dart';
import '../theme/tokens.dart';
import 'common.dart';

/// A series cover with a calm placeholder while loading or when missing.
class CoverImage extends StatelessWidget {
  const CoverImage({super.key, required this.url, this.radius = Radii.cover});

  final String? url;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final placeholder = ColoredBox(
      color: c.raised,
      child: Center(
        child: Icon(Icons.menu_book_outlined, color: c.muted, size: 28),
      ),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: url == null
            ? placeholder
            : LayoutBuilder(
                // Covers are shown small but published large. Decoding them
                // at the size they are drawn keeps scrolling smooth and leaves
                // memory for reader pages.
                builder: (context, box) {
                  final px = box.maxWidth.isFinite
                      ? (box.maxWidth * MediaQuery.devicePixelRatioOf(context))
                            .round()
                      : null;
                  return CachedNetworkImage(
                    imageUrl: url!,
                    fit: BoxFit.cover,
                    memCacheWidth: px,
                    fadeInDuration: const Duration(milliseconds: 150),
                    placeholder: (_, _) => ColoredBox(color: c.raised),
                    errorWidget: (_, _, _) => placeholder,
                  );
                },
              ),
      ),
    );
  }
}

/// Cover, name and one line of detail. The whole card is one tap target.
class SeriesCard extends StatelessWidget {
  const SeriesCard({
    super.key,
    required this.name,
    required this.detail,
    required this.coverUrl,
    required this.onTap,
  });

  final String name;
  final String detail;
  final String? coverUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.cover),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CoverImage(url: coverUrl),
          const SizedBox(height: Gap.s),
          Text(
            name,
            style: text.labelLarge,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            style: text.bodySmall?.copyWith(color: c.muted),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Grid of series cards that adapts its column count to the width.
class SeriesGrid extends StatelessWidget {
  const SeriesGrid({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(Gap.xl, Gap.s, Gap.xl, Gap.xxl),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        mainAxisSpacing: Gap.l,
        crossAxisSpacing: Gap.m,
        // Cover (3:4) plus room for two lines of name and one of detail.
        mainAxisExtent: 140 * 4 / 3 + 70 * scale,
      ),
      itemCount: children.length,
      itemBuilder: (_, index) => children[index],
    );
  }
}

/// What to tell the user about a source failure, and what they can do.
({String title, String message}) describeFailure(Object error) {
  return switch (error) {
    ChallengeRequired() => (
      title: 'Verification needed',
      message: 'This source wants a quick browser check before it will show this page.',
    ),
    SourceOffline() => (
      title: 'Could not reach the source',
      message: 'Check your connection and try again.',
    ),
    RateLimited() => (
      title: 'Too many requests',
      message: 'The source asked us to slow down. Try again in a minute.',
    ),
    SourceChanged() => (
      title: 'This source needs an update',
      message: 'The site changed its layout, so shelp cannot read it yet.',
    ),
    SourceNotFound() => (
      title: 'Not found',
      message: 'The source no longer lists this.',
    ),
    _ => (
      title: 'Something went wrong',
      message: 'Try again. If it keeps happening, the source may be down.',
    ),
  };
}

/// Full-area failure with a retry button.
class FailurePanel extends StatelessWidget {
  const FailurePanel({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final f = describeFailure(error);
    return EmptyPanel(
      icon: Icons.cloud_off_outlined,
      title: f.title,
      message: f.message,
      actionLabel: 'Try again',
      onAction: onRetry,
    );
  }
}
