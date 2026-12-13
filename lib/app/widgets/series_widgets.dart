import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/small_cover.dart';
import '../../sources/api/exceptions.dart';
import '../theme/tokens.dart';
import 'common.dart';
import 'cover_cache.dart';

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
                  Widget image(String address, Widget otherwise) =>
                      CachedNetworkImage(
                        imageUrl: address,
                        cacheManager: coverCache,
                        fit: BoxFit.cover,
                        memCacheWidth: px,
                        fadeInDuration: const Duration(milliseconds: 150),
                        placeholder: (_, _) => ColoredBox(color: c.raised),
                        errorWidget: (_, _, _) => otherwise,
                      );
                  // The full cover only where the small one is missing.
                  final small = smallCover(url!);
                  return image(
                    small,
                    small == url ? placeholder : image(url!, placeholder),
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
    this.badge,
  });

  final String name;
  final String detail;
  final String? coverUrl;
  final VoidCallback onTap;

  /// A short label in a box over the top of the cover, such as
  /// "Recently viewed".
  final String? badge;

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
          badge == null
              ? CoverImage(url: coverUrl)
              : Stack(
                  children: [
                    CoverImage(url: coverUrl),
                    Positioned(
                      left: Gap.xs + 2,
                      top: Gap.xs + 2,
                      right: Gap.xs + 2,
                      child: Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Gap.xs + 2,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.bg.withValues(alpha: 0.88),
                            border: Border.all(color: c.accent, width: 1.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            badge!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.labelMedium?.copyWith(
                              color: c.ink,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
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
      // Also when everything fits, so a list can be pulled down to refresh.
      physics: const AlwaysScrollableScrollPhysics(),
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
    SourceOffline(reason: OfflineReason.noInternet) => (
      title: 'No internet connection',
      message: 'Your phone is not connected. Check Wi-Fi or mobile data.',
    ),
    SourceOffline(reason: OfflineReason.addressNotFound) => (
      title: 'Could not find the site',
      message:
          'Its address did not resolve. You may be offline, or this network '
          'may block the site.',
    ),
    SourceOffline(reason: OfflineReason.timedOut) => (
      title: 'The site took too long',
      message:
          'It did not answer in time. The site or the connection is slow '
          'right now.',
    ),
    SourceOffline(reason: OfflineReason.cut) => (
      title: 'The connection was cut',
      message:
          'The site or this network closed the connection. Some networks '
          'block certain sites.',
    ),
    SourceOffline(reason: OfflineReason.insecure) => (
      title: 'The connection was not secure',
      message:
          'Something on this network got in the way, such as a Wi-Fi sign-in '
          'page. Open a browser to check.',
    ),
    SourceOffline(reason: OfflineReason.siteError) => (
      title: 'The site has a problem',
      message:
          'It answered with an error (${error.detail ?? 'server error'}). '
          'This is on the site\'s side.',
    ),
    SourceOffline() => (
      title: 'Could not reach the source',
      message: 'Check your connection and try again.',
    ),
    SetAside() => (
      title: 'Not loaded yet',
      message: 'Another page went first. Try again.',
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

/// Whether a failure may pass by itself, so asking again later is worth it.
/// A verification, a changed site or a missing page stay as they are.
bool worthRetrying(Object error) => switch (error) {
  SourceOffline() || RateLimited() || SetAside() => true,
  SourceException() => false,
  _ => true,
};

/// Asks again when the user comes back to the app, for a failure that may
/// have passed meanwhile, such as a dropped connection.
class RetryOnResume extends StatefulWidget {
  const RetryOnResume({
    super.key,
    required this.error,
    required this.onRetry,
    required this.child,
  });

  final Object error;
  final VoidCallback onRetry;
  final Widget child;

  @override
  State<RetryOnResume> createState() => _RetryOnResumeState();
}

class _RetryOnResumeState extends State<RetryOnResume> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _resumed);
  }

  void _resumed() {
    if (worthRetrying(widget.error)) widget.onRetry();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Full-area failure with a retry button.
class FailurePanel extends StatelessWidget {
  const FailurePanel({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final f = describeFailure(error);
    return RetryOnResume(
      error: error,
      onRetry: onRetry,
      child: EmptyPanel(
        icon: Icons.cloud_off_outlined,
        title: f.title,
        message: f.message,
        actionLabel: 'Try again',
        onAction: onRetry,
      ),
    );
  }
}
