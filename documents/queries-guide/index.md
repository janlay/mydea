
# Queries

A **query** is a service feed that a user can bind to a Collection. Each query declares a `function` name, `title`, optional parameters, filters, paging settings, and an optional `map` function, enabled via `capabilities.query = true`.

The app calls the exported handler function with `(params, context)`. A query returns an array of row objects or a cursor page `{ items, next }`. An optional `map` function converts each row into one or more media items.

See [Extension development basics](/documents/extension-basics/#module-structure) for manifest rules and [the `_mydea` host API](/documents/extension-basics/#network) for runtime helpers.

## Declare a query

Place query objects in `export const queries = [...]` and enable `query: true` in `export const capabilities`.

```js
export const queries = [
  {
    function: "videos",
    title: "Videos",
    icon: "play.rectangle",
    resultType: "youtube",
    preserveOrder: true,
    map: "mapItems",
    params: [
      {
        name: "sort_by",
        title: "Sort by",
        type: "enumeration",
        enumOptions: [{ title: "Best", value: "" }, { title: "Newest", value: "date" }],
      },
      { name: "page", title: "Page", type: "page", defaultValue: "1", collapsed: true },
      { name: "page_size", title: "Page Size", type: "count", defaultValue: "30", required: true, collapsed: true },
    ],
  },
];
```

| Field | Meaning |
| --- | --- |
| `function` | Required. Name of the exported function and the query ID. Never rename it after release. |
| `title` | Required. Display name in the Collection editor. Queries referenced by `capabilities.search` are hidden from the editor automatically. |
| `icon` | An SF Symbol name (or icon value) for the query icon. |
| `description` | Help text shown in the editor. |
| `resultType` | `movie`, `tv`, `mixed`, `video`, or `youtube` (`selected` and `libraries` are used by native services). |
| `fixedLayout` | `landscape` (Backdrop Grid) or `portrait` (Poster Grid). Required for `video` queries. The Collection editor shows no layout choice for a query that sets it. |
| `onSelect` | For `video` queries, `play` (default) starts the player and `detail` opens the source detail. |
| `params` | Parameter definitions. See below. |
| `filters` | Filterable raw-row fields. See below. |
| `map` | Name of an exported function that maps one raw row to `MediaItem[]`. |
| `preserveOrder` | `true` preserves the returned row order. Default `false`. |
| `isPrivate` | `true` isolates raw query cache entries by Profile. Always set `true` for user-dependent queries. Default `false`. |
| `requiresCredential` | `true` or `false`. Overrides `meta.requiresCredential` for this query. |
| `cacheTtlInDays` | Whole number (`>= 0`). Default cache duration in days for a new Collection (`0` disables reload caching). |
| `variables`, `defaultTitle` | Parameter-driven title variables and template for new Collections. |

Invalid boolean or integer types in `isPrivate`, `requiresCredential`, `preserveOrder`, or `cacheTtlInDays` invalidate the module.

## Parameters

A parameter object has the same schema in both `queries[].params` and service-level `config`:

```js
{
  name: "playlist",
  title: "Playlist",
  type: "input",
  required: true,
  paste: true,
  placeholder: "Playlist slug or URL",
  lookup: "playlistName",
}
```

| Field | Meaning |
| --- | --- |
| `name` | Required. Key in the `params` object passed to the query function. |
| `title` | Required. Label shown to the user. |
| `type` | Required. See parameter types below. |
| `defaultValue` | Default value (`value` is an alias). Numbers and booleans are converted to strings unless the parameter type is `boolean`. |
| `required` | `true` requires a non-empty value before saving. The parameter is always included in `params`. |
| `placeholder`, `description` | Hint text and help description. |
| `regexp` | Regular expression pattern that input must match. |
| `enumOptions` | Options for `enumeration` and `multi_select`. |
| `lookup` | Name in `capabilities.lookup` (or exported function name) that returns candidate suggestions. |
| `shortcut` | Name of another parameter whose value and display title this selector populates. Shortcut parameters are not passed to the query function. |
| `belongTo` | `{ paramName, value: [...] }`. Shows this parameter only when `paramName` matches one of the listed values. |
| `hide` | `true` hides the quick-filter control from the Collection header while keeping it in the editor. |
| `collapsed` | `true` places the parameter inside the collapsed `More` section in the editor. |
| `paste` | `true` adds a paste button next to text inputs. |
| `icon` | Icon value (`SF Symbol`, emoji, `builtin:<name>`, `http(s)://`, or `gravatar:<email>`). Parameters with an `icon` appear as quick-filter controls on the Collection header. |

### Types

| Type | Value |
| --- | --- |
| `input` | Free text. |
| `password` | Masked text for keys or tokens in `config`. |
| `constant` | Fixed value supplied by the module. |
| `enumeration` | Single selection from `enumOptions` or `lookup`. |
| `multi_select` | Multiple selections from `enumOptions`, passed as comma-separated values. |
| `boolean` | Switch passed as a JavaScript `boolean`. |
| `count` | Whole number (such as page size). |
| `page` | Page number for paged queries. Page size comes from the `count` parameter default (`20` if omitted). |
| `offset` | Zero-based item offset. |
| `people` | Person picker backed by a `lookup` handler. Stores the selected person ID as `value` and display name as `title`. |
| `language`, `region` | System-provided language or region picker. |
| `youtubeChannel`, `youtubePlaylist` | Account-backed YouTube shortcuts (for the built-in YouTube module). |

An unknown `type` invalidates the module.

### Options

Each entry in `enumOptions` requires `title` (`value` defaults to `title` if omitted):

1. `isGroup: true` renders a non-selectable group header.
2. A title consisting only of hyphens (such as `"-"`) renders a menu separator line.
3. `icon` adds an SF Symbol, emoji, or image icon (used for Collection header quick-filter buttons).
4. A key starting with `@` adds a visibility condition: `"@type": ["movies"]` shows the option only when parameter `type` equals `"movies"`.

Mydea localizes option `title` values via `translation`, never `value`.

## Query function

The host calls the exported query function with `(params, context)`:

- `params`: Keys are parameter names. Values are strings except for `boolean` parameters (`true`/`false`).
  - Optional parameters with no value are omitted; check `params.name` before use.
  - `shortcut` parameters are excluded from `params`.
  - Paging values are injected into `page`, `count`, `offset`, and `cursor` (when the previous response returned `{ items, next }`).
  - A parameter named `language` receives the resolved metadata language when unset; `timezone` receives the device time zone when blank.
- `context`: `{ schemaVersion, callId, locale, signedIn?, deadlineMs }`.

Return either an array of raw row objects or `{ items: [...], next: "<cursor>" }`:

```js
export async function videos(params, context) {
  var p = params || {};
  var size = Math.max(1, _mydea.intValue(p.page_size) || 30);
  var page = Math.max(1, _mydea.intValue(p.page) || 1);
  var url = "https://example.com/api/list?offset=" + (page - 1) * size + "&n=" + size;
  if (_mydea.text(p.sort_by)) url += "&sort=" + encodeURIComponent(p.sort_by);
  var response = await _mydea.http.get(url, { headers: { Accept: "application/json" } });
  if (response.error) throw new Error(response.error);
  if (response.statusCode !== 200 || !Array.isArray(response.data)) {
    throw new Error("Example request failed");
  }
  return response.data;
}
```

Rules:

1. Return objects only. Non-object rows are dropped.
2. Return `[]` (or `{ items: [] }`) when there are no results; empty results are not cached.
3. Throw `new Error("text")` or `_mydea.fail(...)` on failure instead of returning `[]`.
4. Keep query functions side-effect free.

## Rows and the map step

Query execution runs in two phases:

1. The query function returns raw rows, which the app caches.
2. The app applies filters and sorting to the raw rows, then calls `map` on the remaining rows.

A `filters` entry declares a raw-row property for user filtering and sorting:

```js
filters: [
  { key: "title", title: "Title", type: "text" },
  { key: "duration", title: "Duration (sec)", type: "number" },
  { key: "publishedAt", title: "Published", type: "date" },
]
```

Supported filter types are `text`, `number`, `date`, and `boolean`. You can also set `description` (shown below the filter row to clarify scale, such as rating ranges) and `valueSet` (`"language"`, `"country"`, or `"contentRatingLimit"`).

The `map` function receives a one-element array `[row]` and returns `MediaItem[]`. It can return `[]` to drop a row or multiple items to split a row, and the host preserves `serviceFields` automatically.

```js
export function mapItems(rows) {
  var row = rows[0] || {};
  if (!_mydea.text(row.videoId)) return [];
  return [_mydea.youtubeItem(row)];
}
```

If `map` is omitted, rows must follow the item shape (built with `_mydea.mediaItem` or `_mydea.youtubeItem`). Filters then act directly on those item properties.

### Item shape

`_mydea.mediaItem(input)` builds a normalized item. Include `id`, `type`, `title`, `mediaType`, `link`, `poster`, `releaseDate`, `description`, optional `directors` and `cast` (up to 10 names from the same response), and external IDs (`tmdbId`, `imdbId`, `tvdbId`, `doubanId`, `letterboxId`, `tomatoId`).

See the [shapers](/documents/extension-basics/#shapers) and [result schema](/documents/extension-basics/#result-schema) for the full field list.

## Lookup functions

Declare lookup handlers in `capabilities.lookup` (`{ "<name>": "<fn>" }`) and reference the lookup name in a parameter's `lookup` field. The host calls `(request, context)` where `request` is `{ keyword }` (`keyword` may be empty):

```js
export const capabilities = {
  query: true,
  lookup: { playlists: "playlists" },
};

export async function playlists(request) {
  var response = await _mydea.http.get("https://example.com/api/playlists");
  if (response.error || !Array.isArray(response.data)) throw new Error("Invalid response");
  return response.data.map(function (p) {
    return { value: String(p.slug), title: String(p.title) };
  });
}
```

Each candidate object supports `value`, `title`, `subtitle`, `image`, and `isGroup`. Candidates without `value` are dropped unless `isGroup` is `true`. When `keyword` is empty on a non-private `enumeration` parameter, the app caches lookup results for 1 day.

## Titles with variables

Queries can set default Collection titles from parameter values:

```js
variables: [{ name: "_playlist", title: "Playlist", param: "playlist" }],
defaultTitle: "$_playlist",
```

## Localization

`export const translation` maps exact English source strings (`title`, `description`, `placeholder`, option titles, filter titles, and variable titles) to locale tags:

```js
export const translation = {
  "Videos": { "zh-Hans": "视频", ja: "動画", "*": "Videos" },
};
```

1. Write all declared strings in English and match the key exactly.
2. Tags are matched case-insensitively from most specific to least specific (`zh-hans-cn`, `zh-cn`, `zh-hans`, `zh`, `*`).
3. Option `value` fields, parameter `name` keys, and thrown `Error` messages are never translated by `translation`.
4. Use `_mydea.formatDate(value, options)` to format dates according to the user's App Language and Region.

## Online video

Use `resultType: "video"` for standalone videos from your website. Every video query must set `fixedLayout`: `landscape` shows Backdrop Grid and `portrait` shows Poster Grid. The app displays each item without a movie or TV database match. Keep the item ID stable across refreshes. The `link` points to the web page.

For a stable public stream, set `videoUrl` on the item. For a signed URL or a stream that needs headers, omit `videoUrl` and declare a resolver. The app caches query rows, so keep credentials and temporary URLs out of them. Declare the API and media hosts in `meta.domains`.

```js
export const schemaVersion = 1;
export const meta = {
  id: "clips", name: "Clips", version: "1", author: "Example",
  url: "https://example.com/", domains: ["example.com"],
};
export const capabilities = { query: true, playback: { resolve: "stream" } };
export const queries = [
  { function: "latest", title: "Latest clips", resultType: "video", fixedLayout: "landscape", onSelect: "play" },
];

export async function latest() {
  return [
    _mydea.mediaItem({ id: "clips:1", title: "Trailer", mediaType: "video",
      link: "https://example.com/watch/1", videoUrl: "https://cdn.example.com/1.mp4" }),
    _mydea.mediaItem({ id: "clips:2", title: "Interview", mediaType: "video",
      link: "https://example.com/watch/2", poster: "https://example.com/2.jpg" }),
  ];
}

export async function stream(request, context) {
  const response = await _mydea.http.get(
    "https://example.com/api/stream?id=" + encodeURIComponent(request.id)
  );
  if (response.error || !response.data || !response.data.url) return { sources: [] };
  return { sources: [{ url: response.data.url, headers: { Referer: "https://example.com/" } }] };
}
```

Replace the example URLs with your endpoints. Selecting the trailer uses the direct address. Selecting the interview calls `stream({ id: "clips:2", query: "latest" }, context)` each time. The resolver bypasses the HTTP cache. Return sources in preference order. Mydea selects the first valid HTTP(S) address on a declared domain. An empty list reports playback failure.

Use only `Referer`, `Origin`, and `User-Agent` in `headers`. Do not include cookies or authorization headers. Streams with headers use AVFoundation. Test header delivery on your target devices, including HLS segments and redirects.
