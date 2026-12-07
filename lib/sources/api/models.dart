import 'package:flutter/foundation.dart';

/// The sections a source can offer in Discover.
enum CatalogSection { popular, trending, latest, recentlyAdded }

/// How a source was provided. See docs/SOURCES.md.
enum SourceKind { builtin, template, user }

@immutable
class SourceInfo {
  const SourceInfo({
    required this.id,
    required this.name,
    required this.baseUrl,
    this.language = 'en',
    this.kind = SourceKind.builtin,
    this.sections = const {CatalogSection.latest},
    this.supportsSearch = true,
  });

  /// Stable id, used as the database key. Never shown to the user.
  final String id;
  final String name;
  final String baseUrl;
  final String language;
  final SourceKind kind;

  /// Sections this source can list. The UI offers only these.
  final Set<CatalogSection> sections;
  final bool supportsSearch;
}

@immutable
class BrowseRequest {
  const BrowseRequest({required this.section, this.page = 1});

  final CatalogSection section;
  final int page;
}

/// One page of results.
@immutable
class Paged<T> {
  const Paged({required this.items, required this.hasMore});

  final List<T> items;
  final bool hasMore;
}

/// A series as it appears in a list.
@immutable
class SeriesSummary {
  const SeriesSummary({
    required this.key,
    required this.name,
    required this.url,
    this.coverUrl,
    this.latestChapterText,
  });

  /// The source's own id for the series (slug or id).
  final String key;
  final String name;
  final String url;
  final String? coverUrl;
  final String? latestChapterText;
}

/// Everything a source knows about one series.
@immutable
class SeriesDetails {
  const SeriesDetails({
    required this.key,
    required this.name,
    required this.url,
    this.alternativeNames = const [],
    this.coverUrl,
    this.description,
    this.author,
    this.artist,
    this.type,
    this.status,
    this.genres = const [],
  });

  final String key;
  final String name;
  final String url;

  /// Other names the site lists for the series. These feed title matching.
  final List<String> alternativeNames;
  final String? coverUrl;
  final String? description;
  final String? author;
  final String? artist;

  /// "manhwa", "manhua", "manga", as the site states it.
  final String? type;
  final String? status;
  final List<String> genres;
}

@immutable
class ChapterInfo {
  const ChapterInfo({
    required this.key,
    required this.numberText,
    this.number,
    this.name,
    this.volume,
    this.groupName,
    this.uploadedAt,
    this.locked = false,
  });

  final String key;

  /// The label exactly as the source shows it.
  final String numberText;

  /// Parsed number, or null when it cannot be read with confidence.
  final double? number;
  final String? name;
  final String? volume;
  final String? groupName;
  final DateTime? uploadedAt;

  /// Paid or early-access chapters are listed but never opened.
  final bool locked;
}

@immutable
class PageImage {
  const PageImage({required this.url, this.headers = const {}});

  final String url;

  /// Headers the image host requires, if any.
  final Map<String, String> headers;
}
