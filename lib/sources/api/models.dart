import 'package:meta/meta.dart';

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
    this.publishesManga = false,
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

  /// Whether this source carries Japanese manga. Scanlation sites label
  /// types carelessly (a Korean series marked "Manga", or "Manga" as the
  /// template's default), so a source's "manga" is believed only when it is
  /// known to publish manga. See `shelfOf`.
  final bool publishesManga;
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
    this.alternativeNames = const [],
    this.author,
    this.type,
    this.status,
    this.chapterCount,
    this.latestChapterNumber,
    this.latestChapterAt,
  });

  /// The source's own id for the series (slug or id).
  final String key;
  final String name;
  final String url;
  final String? coverUrl;

  /// Filled when the listing already carries them; they feed title matching.
  final List<String> alternativeNames;
  final String? author;
  final String? type;
  final String? status;
  final int? chapterCount;
  final double? latestChapterNumber;
  final DateTime? latestChapterAt;

  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'url': url,
    'coverUrl': coverUrl,
    'alternativeNames': alternativeNames,
    'author': author,
    'type': type,
    'status': status,
    'chapterCount': chapterCount,
    'latestChapterNumber': latestChapterNumber,
    'latestChapterAt': latestChapterAt?.toIso8601String(),
  };

  factory SeriesSummary.fromJson(Map<String, Object?> json) => SeriesSummary(
    key: json['key']! as String,
    name: json['name']! as String,
    url: json['url']! as String,
    coverUrl: json['coverUrl'] as String?,
    alternativeNames: ((json['alternativeNames'] as List?) ?? const [])
        .cast<String>(),
    author: json['author'] as String?,
    type: json['type'] as String?,
    status: json['status'] as String?,
    chapterCount: json['chapterCount'] as int?,
    latestChapterNumber: (json['latestChapterNumber'] as num?)?.toDouble(),
    latestChapterAt: json['latestChapterAt'] == null
        ? null
        : DateTime.tryParse(json['latestChapterAt']! as String),
  );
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
    this.chapterCount,
    this.previewChapters = const [],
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
  final int? chapterCount;

  /// The newest few chapters, when the listing already carries them. The full
  /// list comes from [Source.chapters].
  final List<ChapterInfo> previewChapters;

  Map<String, Object?> toJson() => {
    'key': key,
    'name': name,
    'url': url,
    'alternativeNames': alternativeNames,
    'coverUrl': coverUrl,
    'description': description,
    'author': author,
    'artist': artist,
    'type': type,
    'status': status,
    'genres': genres,
    'chapterCount': chapterCount,
    'previewChapters': [for (final c in previewChapters) c.toJson()],
  };

  factory SeriesDetails.fromJson(Map<String, Object?> json) => SeriesDetails(
    key: json['key']! as String,
    name: json['name']! as String,
    url: json['url']! as String,
    alternativeNames: ((json['alternativeNames'] as List?) ?? const [])
        .cast<String>(),
    coverUrl: json['coverUrl'] as String?,
    description: json['description'] as String?,
    author: json['author'] as String?,
    artist: json['artist'] as String?,
    type: json['type'] as String?,
    status: json['status'] as String?,
    genres: ((json['genres'] as List?) ?? const []).cast<String>(),
    chapterCount: json['chapterCount'] as int?,
    previewChapters: [
      for (final c in (json['previewChapters'] as List?) ?? const [])
        ChapterInfo.fromJson((c as Map).cast<String, Object?>()),
    ],
  );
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

  Map<String, Object?> toJson() => {
    'key': key,
    'numberText': numberText,
    'number': number,
    'name': name,
    'volume': volume,
    'groupName': groupName,
    'uploadedAt': uploadedAt?.toIso8601String(),
    'locked': locked,
  };

  factory ChapterInfo.fromJson(Map<String, Object?> json) => ChapterInfo(
    key: json['key']! as String,
    numberText: json['numberText']! as String,
    number: (json['number'] as num?)?.toDouble(),
    name: json['name'] as String?,
    volume: json['volume'] as String?,
    groupName: json['groupName'] as String?,
    uploadedAt: json['uploadedAt'] == null
        ? null
        : DateTime.tryParse(json['uploadedAt']! as String),
    locked: json['locked'] == true,
  );
}

@immutable
class PageImage {
  const PageImage({
    required this.url,
    this.width,
    this.height,
    this.headers = const {},
  });

  final String url;

  /// Pixel size, when the source states it. Lets the reader reserve the right
  /// space before the image arrives.
  final int? width;
  final int? height;

  /// Headers the image host requires, if any.
  final Map<String, String> headers;
}
