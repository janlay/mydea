
# Queries

A **query** is a service feed that a user can bind to a Collection. Each query declares a `function` name and a `title`. It can also declare parameters, filters, paging settings, and a `map` function.

The app calls the exported handler function with `(params, context)`. A query returns an array of row objects, one page at a time (see [Paging](#paging)). An optional `map` function converts each row into one or more media items.

See [Extension development basics](/documents/extension-basics/#module-structure) for manifest rules and [the `_mydea` host API](/documents/extension-basics/#network) for runtime helpers.

## Declare a query

Place query objects in `export const queries = [...]`. In `export const capabilities`, use `query: true` or `query: {}` to enable queries. Use `query: { resolveImage: "image" }` to also set a [default poster handler](#posters-resolved-on-demand).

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
| `resultType` | `movie`, `tv`, `mixed`, `video`, `tvlive`, or `youtube` (`selected` and `libraries` are used by native services). |
| `fixedLayout` | `landscape` (Backdrop Grid) or `portrait` (Poster Grid). Required for `video` queries; `tvlive` defaults to `landscape`. The Collection editor shows no layout choice for a query that sets it. |
| `onSelect` | For `video` and `tvlive` queries, `play` (default) starts the player and `detail` opens the source detail. |
| `params` | Parameter definitions. See below. |
| `filters` | Filterable raw-row fields. See below. |
| `map` | Name of an exported function that maps one raw row to `MediaItem[]`. |
| `resolveImage` | Omit to inherit the service's [poster handler](#posters-resolved-on-demand). Set an exported function name to override it or `null` to use the row's `poster` directly. |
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
  - Mydea writes the paging values into your `page`, `count`, and `offset` parameters. See [Paging](#paging).
  - A parameter named `language` receives the resolved metadata language when unset; `timezone` receives the device time zone when blank.
- `context`: `{ schemaVersion, callId, locale, signedIn?, deadlineMs }`.

Return an array of raw row objects:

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
2. Return `[]` when there are no results; empty results are not cached.
3. Throw `new Error("text")` or `_mydea.fail(...)` on failure instead of returning `[]`.
4. Keep query functions side-effect free.

## Paging

A query supports paging only when it declares a parameter of type `page`. Without one, Mydea requests the query once. Declare a `count` parameter for the page size:

```js
params: [
  { name: "page", title: "Page", type: "page", defaultValue: "1", collapsed: true },
  { name: "page_size", title: "Page Size", type: "count", defaultValue: "30", collapsed: true },
]
```

1. Mydea finds these parameters by `type`, not by `name`. The function reads them under the names that you declare.
2. Page numbers start at `1`. The page size is the `defaultValue` of the `count` parameter, or `20` when there is none.
3. While more results exist, return exactly the page size in rows. A shorter page means the end of the list. Count the rows that the function returns, before filters and `map`.
4. Return `[]` for a page after the end.
5. Give each row a stable `id`, and do not repeat rows between pages. Mydea removes duplicates, and stops when a page is the same as the page before it.
6. An `offset` parameter does not enable paging by itself. For an API that takes an offset, compute it from the page number and the page size, as the [example above](#query-function) does.

If the website has a fixed page size, use it as the `defaultValue` of the `count` parameter. The user can change that value, so when it differs from the size of the website, fetch the website pages that cover the requested range and return that slice.

Mydea does not support cursor paging: it does not pass a `cursor` parameter, and a `{ items, next }` result gives an empty list. For an API that only has cursors, follow the cursors from the first page inside one call until you reach the requested page.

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

### Posters resolved on demand

Some websites use short-lived poster URLs, require specific request headers, or encrypt the image bytes. Mydea calls the exported `resolveImage` handler only when it needs to download a poster.

Set `capabilities.query.resolveImage` once to share a handler across queries. In this example, `latest` inherits `image`, `archive` uses its own handler, and `live` uses the original `poster` URL.

```js
export const capabilities = { query: { resolveImage: "image" } };
export const queries = [
  { function: "latest", title: "Latest", resultType: "video", fixedLayout: "portrait" },
  { function: "archive", title: "Archive", resultType: "video", fixedLayout: "portrait", resolveImage: "archiveImage" },
  { function: "live", title: "Live", resultType: "video", fixedLayout: "landscape", resolveImage: null },
];
```

To enable a handler for just one query, keep `query: true` and name the handler on that query. Here `image` receives the original row returned by `latest`, including the `cover` field that `toItems` leaves out.

```js
export const queries = [
  { function: "latest", title: "Latest", resultType: "video", fixedLayout: "portrait", map: "toItems", resolveImage: "image" },
];

export async function latest() {
  const response = await _mydea.http.get("https://example.com/api/latest");
  if (response.error || !Array.isArray(response.data)) throw new Error("Invalid response");
  return response.data; // [{ vid, name, cover }]
}

export function toItems(rows) {
  return rows.map((row) => _mydea.mediaItem({ id: "clips:" + row.vid, title: row.name, mediaType: "video" }));
}

export async function image(raw, context) {
  if (!raw.cover) return null;
  const response = await _mydea.http.get(
    "https://example.com/api/cover?key=" + encodeURIComponent(raw.cover)
  );
  return response.error || !response.data ? null : response.data.url;
}
```

When a CDN requires request headers or serves encrypted image bytes, return a descriptor object instead of a plain URL string:

```js
export async function image(raw, context) {
  if (!raw.cover) return null;
  return {
    url: raw.cover,
    headers: { Referer: "https://example.com/" },
    decrypt: {
      algorithm: "aes-128-cbc",
      key: "0123456789abcdef",
      iv: "fedcba9876543210",
      padding: "none",
    },
  };
}
```

1. `raw` is the object that the query function returned, before `map`. `_mydea.mediaItem` drops fields that it does not know, so return plain objects and use `map` when the function needs other fields.
2. Return one of:
   - an HTTP or HTTPS image URL string;
   - a descriptor object `{ url, headers?, decrypt? }`;
   - `null` (or an empty URL) when the item has no poster.
   Raw image bytes and `data:` addresses are not supported.
3. `headers` is optional and accepts only `Referer`, `Origin`, and `User-Agent`. Values must not contain control characters; any other header rejects the result.
4. `decrypt` is optional and lets Mydea decrypt ciphertext images natively before caching:

   | Field | Rule |
   | --- | --- |
   | `algorithm` | `"aes-128-cbc"` or `"aes-256-cbc"`. |
   | `encoding` | `"utf8"` (default), `"hex"`, or `"base64"`, applied to both `key` and `iv`. |
   | `key` | Decodes to 16 bytes for AES-128 or 32 bytes for AES-256. |
   | `iv` | Decodes to 16 bytes. |
   | `padding` | `"pkcs7"` (default) or `"none"`. Ciphertext must consist of complete 16-byte blocks. |

   With `decrypt`, Mydea rejects empty responses and bodies larger than 20 MiB. Already-plaintext images pass through unchanged; otherwise Mydea decrypts the body, checks the image signature (JPEG, PNG, WebP, GIF, or BMP), and caches only the plaintext file.
5. The function applies to the poster of every row of the query. A `backdrop` on the row must be a direct address. A video without a `backdrop` uses the resolved poster in both layouts.
6. Give each row a stable `id`. Mydea caches the image by the query, the `id`, and the `poster` text of the row, and reuses the cached file (including offline) without calling the function again.
7. Keep the function fast, with one request at most. Calls to one module run one at a time, so a slow function delays its queries and playback.
8. `playback.detail` does not use this function. Return a direct `poster` address there.

If a plain URL can be computed without a request, does not expire, and needs neither custom headers nor decryption, compute it in the query function and set `poster` instead. Mydea versions without `resolveImage` ignore the field.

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

Use `resultType: "video"` for standalone videos from your website. Every video query must set `fixedLayout`: `landscape` shows Backdrop Grid and `portrait` shows Poster Grid. The app displays each item without a movie or TV database match. If your service plays movies and shows, use [works](#movies-and-shows-that-your-service-can-play) instead. Keep the item ID stable across refreshes. The `link` points to the web page.

For a stable public stream, set `videoUrl` on the item. For a signed URL or a stream that needs headers, omit `videoUrl` and declare a resolver. The app caches query rows, so keep credentials and temporary URLs out of them. Include API, stream, and playlist hosts in [`meta.domains`](/documents/account-login/#allowed-hosts). If a provider uses arbitrary CDN hosts, `domains: ["*"]` also permits requests to any HTTP(S) host.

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

`headers` is optional and accepts only `Referer`, `Origin`, and `User-Agent`. Add a header only when the stream server requires it. Do not include cookies or authorization headers. Most streams do not need `User-Agent`. Set it only when the server rejects the player's own agent, because the default `User-Agent` and the **User-Agent** setting of the service apply to `_mydea.http` requests, not to playback streams. Streams with headers use AVFoundation. Test header delivery on your target devices, including HLS segments and redirects.

Set `onSelect: "detail"` to open a detail page instead of the player. The page plays the video, and lists the episodes when the resolver returns a `playlist`.

### Live TV channels

Use `resultType: "tvlive"` for live channels. Playback works as in a `video` query. The card shows the channel logo and name, then the current program, with a progress bar for the program time.

```js
_mydea.mediaItem({
  id: "news-1", title: "News One", mediaType: "video", backdrop: "https://example.com/news.jpg",
  channelLogo: "https://example.com/news-logo.png",
  programTitle: "Evening Report", programStart: 1798362000, programEnd: 1798365600,
})
```

`title` is the channel name. All program fields are optional. `channelLogo` must be an HTTPS URL on a declared domain. `programStart` and `programEnd` are Unix seconds. Without `programTitle`, the card hides the program row.

For a channel that broadcasts only on YouTube, set `sourceType: "youtube"`, `id: "youtube:<video ID>"`, and `videoUrl` to the watch page. The card opens the YouTube player.

`tvlive` needs a Mydea version that supports it. Earlier versions reject the query.

## Movies and shows that your service can play

When the items of your website are movies, shows, or seasons, set `resultType` to `movie`, `tv`, or `mixed`, and declare `capabilities.playback`. Mydea identifies the rows of every such query in the background as soon as the list loads. Your module declares nothing for this.

- An identified row becomes the card of the movie or show. The detail page of the title lists your service as a source. A title that ends with a season (`Severance Season 2`, `庆余年 第二季`) becomes that season.
- A row that Mydea cannot identify stays playable. Selecting it opens a detail page with the data of your website.

Give each row a stable `id`, a `title`, a `mediaType`, and a `releaseDate` (a year is enough). Add `imdbId`, `tmdbId`, or `doubanId` when you know them. Delete `mediaType` from the row when the website does not tell the type.

Declare `playback.detail` when the detail page of your website has more data. It gets the same request as `resolve`, and returns `_mydea.mediaDetail(...)`. Mydea calls it when the row has no year or finds no match, and to fill the detail page of an unidentified video.

```js
export const schemaVersion = 1;
export const meta = {
  id: "cinema", name: "Cinema", version: "1", author: "Example",
  url: "https://example.com/", domains: ["example.com"],
};
export const capabilities = { query: true, playback: { resolve: "stream", detail: "detail" } };
export const queries = [
  { function: "latest", title: "Latest movies", resultType: "movie", fixedLayout: "portrait" },
];

export async function latest() {
  return [
    _mydea.mediaItem({ id: "cinema:1", title: "Metropolis", mediaType: "movie",
      releaseDate: "1927", poster: "https://example.com/1.jpg" }),
  ];
}

export async function detail(request, context) {
  const response = await _mydea.http.get(
    "https://example.com/api/title?id=" + encodeURIComponent(request.id)
  );
  if (response.error || !response.data) return null;
  const title = response.data;
  return _mydea.mediaDetail({
    title: title.name,
    mediaType: "movie",
    releaseDate: title.year,
    alternativeTitles: title.aliases,
    overview: title.summary,
    genres: title.genres,
    poster: title.poster,
    people: (title.cast || []).map((name) => ({ name, role: "Actor" })),
  });
}

export async function stream(request, context) {
  const response = await _mydea.http.get(
    "https://example.com/api/stream?id=" + encodeURIComponent(request.id)
  );
  if (response.error || !response.data || !response.data.url) return { sources: [] };
  return { sources: [{ url: response.data.url }] };
}
```

The detail page shows `title`, `originalTitle`, `englishTitle`, `poster`, `backdrop`, `titleLogoPath`, `releaseDate`, `genres`, `runtime`, `contentRating`, `ratings`, `tagline`, `overview`, and `people`. It hides each field that has no value. Put each value in its own field, not in `overview`. Set the `role` of a person to `Director`, `Writer`, `Actor`, or the name of the character. Mydea uses `alternativeTitles` and the external IDs only to identify the title.
