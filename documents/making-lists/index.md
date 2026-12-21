
# Make a List

A **Mydea List** is a JSON document containing metadata and an `items` array. Mydea's built-in `mydea` service (`list` query) downloads the document, filters and sorts its items, and renders them in a Collection.

To add a List in Mydea, open **Pages**, edit a Page, click **Add Collection**, choose **Mydea** as the service and **List** as the query, enter the list address in **List**, and click **Load**. Once loaded, Mydea fills an empty Collection title from the document's `title`, applies `cacheTtlInDays` when provided, and unlocks **Filter**, **Sort**, and custom card bindings from the item properties.

To control layout, sorting, filters, grouping, and card text, configure the referencing Collection. See [Customizing Mydea](/documents/customizing/) for Page and Collection fields.

## Minimal document

`schemaVersion`, `kind`, `title`, and `items` are required. `kind` must be `"list"`, and `schemaVersion` must be `1`. `title` must contain at least one non-whitespace character. `items` must be an array of JSON objects.

```json
{
  "schemaVersion": 1,
  "kind": "list",
  "title": "Cannes Winners",
  "items": [
    {
      "id": "tmdb:915935",
      "mediaType": "movie",
      "title": "Anatomy of a Fall",
      "releaseDate": "2023-05-21",
      "externalIds": { "tmdb": "915935" }
    }
  ]
}
```

Invalid JSON, a missing required field, an unsupported version or `kind`, a blank title, or a non-object item makes the document invalid.

## List URL

The `url` parameter of the built-in `mydea` service (`list` query) accepts three forms:

- An absolute `http://` or `https://` URL with no whitespace.
- A community short path: `<category>/<collection>/<language>/<name>.list.json`, where `<language>` is a normalized BCP-47 language tag.
- A bare `<name>.list.json` filename when the Collection or Page is subscribed to a community source. Mydea resolves it against that source's `<category>/<collection>/<language>/` directory at runtime.

A leading slash is allowed on relative forms and is stripped before matching. Other relative paths and GitHub Gist shorthands are rejected. Mydea sends `Accept: application/json` and follows HTTP 301/302 redirects.

## Document metadata

These optional top-level fields carry attribution or default caching hints:

| Field | Type | Use |
| --- | --- | --- |
| `author` | string | Creator or publisher. |
| `license` | string | SPDX license identifier (for example, `CC-BY-NC-SA-4.0`). |
| `homepage` | URI string | Creator homepage. |
| `server` | string | Source service or server name. |
| `updatedAt` | date-time string | Last update timestamp (ISO 8601). |
| `description` | string | Description of the list. |
| `tags` | string array | Free-form, case-sensitive classification tags. |
| `cacheTtlInDays` | integer | Suggested cache duration in days (minimum `1`). |

Unknown top-level properties are preserved for forward compatibility.

## Items

Each entry in `items` is a source object. Give each item a stable `id`, a `title`, and at least one supported external identity so Mydea can store and match it in the Catalog. Supply metadata directly when available; otherwise enabled metadata providers can identify the item.

| Field | Type | Notes |
| --- | --- | --- |
| `id` | string | Stable source identifier; recommended. |
| `type` | string | Source type label. Defaults to `mydea`. |
| `mediaType` | `movie`, `tv`, `season`, `episode` | May be inferred during identification when omitted. |
| `seasonNumber` | integer | Season number (`>= 0`) for a `season` item; defaults to `1`. Titles do not select a season. |
| `title`, `originalTitle`, `englishTitle` | string | Display and alternate titles. |
| `name` | string | Parent show title for an `episode` item. |
| `overview` / `description` | string | Item synopsis; `description` is an alias for `overview`. |
| `tagline` | string | Available to filters and card bindings. |
| `releaseDate`, `airDate` | string | Release or air date (`YYYY`, `YYYY-MM-DD`, or ISO 8601). `releaseDate` supplies the year in `Title with Year`. |
| `watched` | boolean | Controls the watched indicator on cards. |
| `addedDate` | date-time string | ISO 8601 timestamp available to sorting, filtering, and card bindings. |
| `duration` | non-negative integer | Duration in seconds. |
| `contentRating`, `genreTitle`, `rating`, `ratingSource` | string/number | Display or filter metadata (`genreTitle` is comma-separated). |
| `videoUrl` | URI string | Direct video URL for immediate playback. |
| `directPlaybackURL` | URI string | External-player fallback URL. |
| `playerType` | `system` or `app` | Playback target (`system` or `app`). |
| `posterPath`, `backdropPath`, `titleLogoPath` | URI strings | Artwork URLs. Artwork fields never restrict the Collection layout at configuration time. |
| `externalIds` | object | Map of supported provider IDs; see below. |
| `tmdbId`, `imdbId`, `tvdbId` | integer/string | Shorthand external IDs (`tmdbId` is an integer; `imdbId` and `tvdbId` are strings). |
| `season`, `episode` | non-negative integer | Season and episode numbers when applicable. |
| `people` | object array | People with `id`, `name`, and `role`; optional `tmdbId`, `imdbId`, and `profilePath` fields are supported. |

Other item properties may be strings, numbers, booleans, objects, arrays, or `null`. Mydea keeps them as custom properties so Collections can filter, sort, group, or bind card rows to them. When all items declare the same `mediaType`, the Collection filter editor locks the target type to that media type automatically.

### External IDs

`externalIds` maps supported provider keys (`plex`, `tmdb`, `imdb`, `tvdb`, `trakt`, `douban`, `letterboxd`, `rottentomatoes`) to string identifiers. At least one supported ID allows Catalog storage. The shorthand fields `tmdbId`, `imdbId`, and `tvdbId` are also accepted.

```json
"externalIds": {
  "tmdb": "915935",
  "imdb": "tt10370710"
}
```

## Publishing checklist

1. Serve UTF-8 JSON at a stable HTTP(S) address or publish it in a Community collection folder.
2. Include `schemaVersion: 1`, `kind: "list"`, a non-blank `title`, and an `items` array of objects.
3. Give each item a stable `id` or supported external ID, plus `mediaType` when known.
4. Keep custom item properties consistent across entries when Collections will filter, sort, group, or bind them.
5. Set `updatedAt` and `cacheTtlInDays` so clients understand freshness.
