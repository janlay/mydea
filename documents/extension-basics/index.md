
# Extension development basics

A Mydea extension is a JavaScript service module. It declares `schemaVersion`, `meta`, `queries`, and `capabilities`. The app runs each module in QuickJS with the `_mydea` host API. Start with the [module rules](#rules-for-coding-agents), then review the [complete examples](#public-video-list).

Declare [allowed hosts](/documents/account-login/#allowed-hosts) in `meta.domains` and credential proxies in `capabilities.uses`. Use `_mydea` for HTTP requests, HTML selection, logging, storage, and helpers. The runtime does not provide `fetch`, `console`, timers, or a browser DOM.

Built-in modules ship with the app. Installed extensions update as described in [Distribution](#distribution). Embedded Community extension installation is shown only when the app declares support. See the [manifest declarations](#exports) and [host API](#network) for the contracts.

## Detailed reference: Overview

A Mydea service module is a single JavaScript file. It tells the app which queries, search handlers, lookups, metadata providers, account checks, or activity sync handlers a service offers.

Read this page first, then read [Queries](/documents/queries-guide/), [Search](/documents/search/), [Account login](/documents/account-login/), and [Subtitles](/documents/subtitles/).

### Rules for coding agents

1. Write one file named `<Name>.js`.
2. Write ES module syntax with `export` on declarations and handler functions. Only exported handlers are callable by the host.
3. Set `export const schemaVersion = 1;` and `export const capabilities = { ... };`. Modules without `schemaVersion: 1` do not load, and undeclared capabilities stay off.
4. Limit `meta.domains` to the hosts needed for requests, redirects, and playback. Use `domains: ["*"]` only if the module needs access to arbitrary hosts.
5. Declare every credential proxy (`"tmdb"`, `"trakt"`, `"pms"`) in `capabilities.uses`.
6. Do not use `import`, `require`, `fetch`, `console`, `setTimeout`, or the DOM. The runtime does not define them.
7. Use only `_mydea` for network, HTML parsing, logging, storage, and helpers. See the [host API](#network).
8. Use `<placeholder>` text for credentials in code and documentation. Never embed a real secret in a script.
9. Throw `new Error("text")` (in English) for user-readable errors, or `throw _mydea.fail(kind, message)` for typed failures.

### Module structure

Only `schemaVersion`, `meta`, `queries`, and `capabilities` are mandatory. A [subtitle provider](/documents/subtitles/) does not need `queries`.

| Export | Purpose |
| --- | --- |
| `schemaVersion` | Contract version. Must be `1`. |
| `meta` | Identity, version, and allowed hosts (`domains`). |
| `capabilities` | Explicit capability map (`query`, `search`, `lookup`, `playback`, `metadata`, `account`, `activity`, `subtitles`, `uses`). |
| `title` | Optional display title. Defaults to `meta.name`. |
| `config` | User-editable settings (API key, time-out, concurrency). |
| `queries` | Array of queries that the service offers. |
| `translation` | Localized UI strings by locale tag. |
| `signIn` | Web sign-in declaration. Reference it in `capabilities.account.signIn`. |
| `blockRedirects` | Hosts that indicate a site block page. |
| `metadataIdentities` | External IDs accepted by metadata handlers. Reference it in `capabilities.metadata.identities`. |

Each query's `function` and `map`, each `lookup` handler, and every capability handler must be an exported function. Top-level helper functions cannot be called by the core unless named in `capabilities` or `queries`.

The example below is the smallest valid module:

```js
export const schemaVersion = 1;

export const meta = {
  description: "Example service",
  version: "1",
  id: "example",
  name: "Example",
  author: "<your name>",
  url: "https://example.com/",
  domains: ["example.com"],
};

export const queries = [
  { function: "latest", title: "Latest", resultType: "movie" },
];

export const capabilities = {
  query: true,
};

export async function latest() {
  var response = await _mydea.http.get("https://example.com/api/latest");
  if (response.error) throw new Error(response.error);
  return response.data.map(function (row) {
    return _mydea.mediaItem({ id: "example:" + row.id, title: row.title, mediaType: "movie", link: row.url });
  });
}
```

### How the app loads a module

1. The app evaluates `BuiltinPlatformKit.js`, which defines `_mydea`.
2. The app evaluates the module and publishes exported names on `globalThis`.
3. The extractor reads `schemaVersion`, `meta`, `capabilities`, `config`, `queries`, `translation`, `signIn`, and `blockRedirects`.
4. If `schemaVersion` is missing or not `1`, or if `meta`, `config`, `queries`, or `signIn` fail validation, the module does not load and writes a `WARN` log.
5. An invalid capability declaration disables only that capability and logs a `WARN` with the module ID, capability ID, and field.
6. The module needs at least one usable query with a non-empty `function` and `title`, or a valid `capabilities.subtitles` declaration.
7. The module ID comes from `meta.id` (falling back to the lowercase filename without `.js`). Never change `meta.id` after release because it keys settings, storage, cookie jars, and caches.

### Runtime

The app runs each module in QuickJS on its own dedicated thread across all platforms.

| Limit | Value |
| --- | --- |
| Memory per module runtime | 64 MB |
| Stack size | 1 MB |
| Call execution time | 60 s (`query`/`search` 60 s, `metadata` 20 s, `lookup`/`account` 15 s, `subtitles` 30 s). Network wait time does not count against script CPU time. |
| Promise settle wait after return | 5 s of script work |
| Request time-out | 12 s default; user configurable from 1 to 30 s |

Single network calls block the module thread until complete, so `Promise.all` over `_mydea.http.get` still runs sequentially. Use `_mydea.http.getAll` or `_mydea.http.postAll` for parallel batches. When a call is cancelled (such as navigating away or losing a provider race), QuickJS interrupts execution and in-flight HTTP calls return `{ error: "cancelled" }`.

### Errors

1. `throw new Error("text")` produces a user-visible failure (`forUser: true`). Keep the message concise and in English.
2. `throw _mydea.fail(kind, message?, details?)` produces a typed failure for the core:
   - `"failed"`: plain error (`forUser: true` only with a message on `Error`).
   - `"unauthorized"`: marks an account or key invalid and triggers credential gating.
   - `"notFound"`: tells the metadata funnel to skip to the next provider.
   - `"rateLimited"`: triggers rate-limit queue retry (`details.retryAfterSecs`).
   - `"blocked"`: triggers blocked-load handling (background retries and stale-cache fallback).
   - `"invalidInput"`: invalid caller input.
   - `"unavailable"`: site down or changed format (`forUser: false`).
3. Non-`Error` throws and runtime exceptions (`TypeError`, etc.) are technical failures (`forUser: false`) logged without exposing script text to users.
4. Network transport failures return `{ error: "text" }` without throwing. Always test `response.error`.
5. Non-2xx HTTP responses return `{ data, statusCode, headers }`. Always test `response.statusCode`.
6. Queries returning `[]` are valid and are not cached.

### Caching

The app caches raw rows per query. The cache key includes `meta.version`, query function, effective parameters, resolved language/region, and module configuration.

1. Increment `meta.version` when changes alter query requests or row structure so old cache entries invalidate.
2. Mark user-dependent queries `isPrivate: true` in `queries` so raw results stay isolated per Profile.
3. `cacheTtlInDays` sets the default cache duration for new Collections (`0` disables caching across reloads).

### Testing

Test modules using the app's log output in **Settings > Data > Logs** (`Open Today's Logs` or `Export Logs`) and module logging via `_mydea.log`:

1. Write diagnostic messages with `_mydea.log.debug(msg)`, `_mydea.log.info(msg)`, or `_mydea.log.warn(msg)` (up to 100 lines per call). Never log cookies, passwords, or request secrets.
2. Open a Collection that uses your query and inspect the logs:
   - `Platform JS returned N raw rows` confirms the query returned rows.
   - `HTTP blocked by JS domain policy` indicates a host missing from `meta.domains`.
   - `JS call failed` reports thrown errors and decode mismatches with JSON paths.
   - `Platform query returned no rows, not cached` indicates an empty result.
3. Verify the JavaScript syntax parses cleanly as an ES module (`node --check` on a `.mjs` copy).
4. Verify every `_mydea` call matches the [host API](#network), every URL matches the domain rules, and every item conforms to the [result schema](#result-schema).

### Distribution

Built-in modules are bundled in the app. Both built-in and user-added modules follow the same contract:

1. The app remembers the URL an extension was installed from and checks it for newer versions, using `If-None-Match` (`ETag`) to skip unchanged (`304`) responses.
2. Update copies are validated against `schemaVersion` (`1`) and numeric `meta.version` before activation so stale updates never override a newer bundled module.
3. If an update adds new domains in `meta.domains`, new proxies in `capabilities.uses`, or new keys in `capabilities`, the app stages it as pending and asks the user to approve the expanded permissions before activating it.
4. Treat query `function` IDs, parameter `name` values, and `meta.id` as stable public identifiers because saved Collections store them.

## Detailed reference: Module manifest and result schema

The manifest consists of the module's top-level exports evaluated at load time. Two JSON Schemas describe the manifest and item formats:

1. Manifest schema: `/documents/schema/manifest.schema.json`
2. Result schema: `/documents/schema/result.schema.json`

### Exports

| Export | Type | Notes |
| --- | --- | --- |
| `schemaVersion` | integer | Required. Must be `1`. |
| `meta` | object | Required. Identity, version, and `domains`. |
| `capabilities` | object | Required. Declares enabled capabilities and handler names. |
| `title` | text | Display title. Defaults to `meta.name`. |
| `config` | array | Service settings. Uses the same parameter schema as queries. |
| `queries` | array | At least one usable query with non-empty `function` and `title`. Optional for a module that declares `capabilities.subtitles`. |
| `translation` | object | See [Queries](/documents/queries-guide/#localization). |
| `signIn` | object | See [Account login](/documents/account-login/#web-sign-in). |
| `blockRedirects` | array of hosts | See [Account login](/documents/account-login/#block-pages). |
| `metadataIdentities` | array of text | External IDs accepted by metadata handlers. |

### The meta object

| Field | Type | Rule |
| --- | --- | --- |
| `id` | text | Stable lowercase ID. Never change after release. |
| `name` | text | Service display name. |
| `version` | text | Part of the query cache key. Increment when request or row shape changes. |
| `author` | text | Author name. |
| `description` | text | One-line description for the Services list and the install sheet. |
| `url` | text | Service home page URL. |
| `icon` | text | Icon value (`builtin:<Name>`, SF Symbol, emoji, `http(s)://`, or `gravatar:<email>`). Without a value, Mydea uses the icon that the `<head>` of the page at `url` declares. |
| `domains` | array | Required. `example.com` includes subdomains. `*.example.com` covers subdomains only. `["*"]` permits any HTTP(S) host. Mydea warns users about [wildcard access](/documents/account-login/#allowed-hosts) before installation. |
| `requiresCredential` | boolean | Default `false`. Non-boolean values invalidate the module. |
| `playsInBackground` | boolean | Default `false`. Honored only for services with a playback-source adapter (built-in YouTube). |

### Capabilities manifest

Only capabilities declared in `export const capabilities` are active. Handler values are strings naming exported functions in the module.

| Key | Shape | Purpose |
| --- | --- | --- |
| `query` | `boolean` or `{ resolveImage?: "<fn>" }` | Enables `queries` for Collection browsing. The object can set a [default poster handler](/documents/queries-guide/#posters-resolved-on-demand) for all queries. |
| `search` | `{ query, type?, requiresCredential? }` | Enables global search using the named query ID. See [Search](/documents/search/). |
| `playback` | `{ resolve: "<fn>", detail?: "<fn>" }` | Resolve a fresh stream when a user plays a [video](/documents/queries-guide/#online-video). `detail` describes one video. See [Movies and shows that your service can play](/documents/queries-guide/#movies-and-shows-that-your-service-can-play). |
| `lookup` | `{ [name]: "<fn>" }` | Exposes named parameter lookup functions. |
| `metadata` | `{ movie?, series?, seasons?, season?, identities? }` | Enables the module as a Metadata Provider in the identification funnel. |
| `account` | `{ get?, signIn?, writeBack? }` | Enables account status checks (`get`), web sign-in (`signIn`), and outbound watch-state sync (`writeBack`). |
| `activity` | `{ watchlist?, watched?, watching?, seasons?, incremental? }`, where each state is `{ pull?, push? }` | Enables activity sync when one state has a handler. See [Activity sync](#activity-sync). |
| `subtitles` | `{ search, fetch }` | Adds the module to the online subtitle search of the player (`SubtitleQuery` -> `SubtitleCandidate[]` -> `SubtitleFile`). See [Subtitles](/documents/subtitles/). |
| `uses` | `("tmdb" \| "trakt" \| "pms")[]` | Declares which credential proxies the module may call. |

Rules for `metadata`:

1. `identities` (usually referencing `export const metadataIdentities`) lists external IDs the provider can resolve: `tmdb`, `imdb`, `tvdb`, `trakt`, `douban`, `letterboxd`, `rottentomatoes`. An empty list defaults to `tmdb`.
2. Handlers receive `(request, context)` where `request` has `mediaType` (`movie` or `tv`), known IDs (`tmdbId`, `imdbId`, `tvdbId`, `doubanId`, `letterboxId`, `tomatoId`, `traktId`), `seasonNumber`, `includePeople`, and `language`.
3. `movie` and `series` return `_mydea.mediaDetail(...)` or `null`; `seasons` returns `{ [seasonNumber]: episodeCount }` or `null`; `season` returns `_mydea.seasonDetail(...)` or `null`.
4. Throw `_mydea.fail("notFound")` when a title does not exist on the service so the funnel advances immediately.

### Activity sync

`capabilities.activity` declares handlers per state. Each state is `{ pull?, push? }`, and each handler is optional. Each handler value names an exported function. The capability is on when one state has a handler.

| State | Handlers | Meaning |
| --- | --- | --- |
| `watchlist` | `pull`, `push` | Watchlist membership. |
| `watched` | `pull`, `push` | Watched titles. |
| `watching` | `push` | Playback progress. The core only pushes progress. |

| Handler | Arguments | Returns |
| --- | --- | --- |
| `pull` (`watchlist`, `watched`) | `ActivityPageRequest`: `cursor` (text), `limit?` (number or `null`), `since?` (ISO 8601 or `null`), `sinceLowerBound?` (ISO 8601 or `null`), `accountId?` | `ActivityPage`: `items` (array), `nextCursor` (or `next` in schemaVersion 1, text or `null`), `total?` |
| `push` (any state) | `ActivityPushRequest`: `mediaType`, `operation` (`mark`, `unmark`, or `clear`), `tmdbId?`, `imdbId?`, `doubanId?`, `seasonNumber?`, `accountId?` | `ActivityPushAnswer`: `ok?`, `skipped?` (drop the entry, do not retry), `subjectId?`, `clearRemaining?`, `clearRemoved?` |

Rules:

1. `incremental: true` means the `pull` handlers honor `since`. The core then pulls only changes and asks the user before it imports the whole history.
2. `seasons: true` means the platform keeps every activity of a show on a season item, not on the show.
3. The app derives the install dialog's choices from the declared handlers. A state with both handlers offers **Pull and Push**, **Pull Only**, **Push Only**, and **Off**. With only `pull` it offers **Pull Only** and **Off**; with only `push`, **Push Only** and **Off**. A state without handlers is not shown.

Example from the IMDb service (`watchlist` and `watched` only, because IMDb has no progress state):

```js
export const capabilities = {
  activity: {
    watchlist: { pull: "getWatchlist", push: "pushWatchlist" },
    watched: { pull: "getWatchedTitles", push: "pushWatched" },
  },
};

export const pushWatchlist = (request) => pushActivity("watchlist", request);
export const pushWatched = (request) => pushActivity("watched", request);
```

The push handler reads `request.operation` and `request.imdbId`, then performs the platform write for that state.

### Config and queries

`config` and `queries` use the schemas documented in [Queries](/documents/queries-guide/). Validation checks at load time:

1. Every parameter has `name`, `title`, and a known `type`.
2. Every query has `function` and `title`.
3. Every filter has `key`, `title`, and type `text`, `number`, `date`, or `boolean`.
4. `isPrivate` and `requiresCredential` are booleans or `null`.
5. `meta.requiresCredential` is a boolean or `null`.
6. `signIn` (if present) uses `https://`, non-empty `sessionCookies`, and `cookieDomains` matching `meta.domains`.
7. At least one usable query exists, or the module declares `capabilities.subtitles`.

### Result schema

A query returns raw rows, [one page at a time](/documents/queries-guide/#paging). After filtering and sorting, an optional `map` function converts each row into media items built with `_mydea.mediaItem` or `_mydea.youtubeItem`. When `map` is omitted, rows without a `type` field are automatically shaped with `_mydea.mediaItem`.

| Field | Type | Rule |
| --- | --- | --- |
| `id` | text | Required. Stable ID with a service prefix. |
| `type` | text | Source label. Default `url`. |
| `title` | text | Required. |
| `mediaType` | text | Required. `movie`, `tv`, `episode`, `season`, or `video`. |
| `link` | text | Required. Item page URL. Defaults to `id`. |
| `tmdbId` | integer or `null` | External TMDB ID. |
| `imdbId`, `tvdbId`, `doubanId`, `letterboxId`, `tomatoId` | text | External IDs. Omit when unknown. |
| `name`, `originalTitle`, `tagline`, `description` | text | Optional text metadata. |
| `poster`, `backdrop` | text | Absolute HTTPS image URLs. For expiring poster URLs, custom image headers, or encrypted poster images, see [Posters resolved on demand](/documents/queries-guide/#posters-resolved-on-demand). |
| `releaseDate`, `airDate` | text | `YYYY`, `YYYY-MM-DD`, or ISO 8601. `airDate` applies to episodes. |
| `duration` | integer or `null` | Duration in seconds. |
| `durationText` | text | Formatted duration text. |
| `rating`, `ratingSource` | text | Single display rating and source. |
| `ratings` | array | Items `{ source, value }` (both strings). |
| `directors` | string array | Director names in credit order, from the same response. |
| `cast` | string array | Cast names in billing order (up to 10), from the same response. |
| `genreIds`, `genreTitle`, `contentRating`, `originalLanguage`, `originCountry` | mixed | Optional classification fields. |
| `popularity` | number or `null` | Optional popularity score. |
| `voteCount` | integer or `null` | Optional vote count. |
| `adult`, `video` | boolean | Optional flags. |
| `videoUrl` | text | Stable public media URL for a video query. Omit for dynamic playback. YouTube uses its own watch URL. |
| `channelLogo`, `programTitle` | text | For a `tvlive` query. HTTPS logo URL and the title of the current program. |
| `programStart`, `programEnd` | integer | For a `tvlive` query. Program times in Unix seconds. |
| `channelTitle`, `isWatched`, `viewOffset` | mixed | Set by `_mydea.youtubeItem`. `viewOffset` is in milliseconds. |

Use `poster` and `backdrop` in new extensions. Older extension results using `posterPath` and `backdropPath` are still accepted; this does not rename fields in standalone Mydea List files.

The machine-readable schema is at `/documents/schema/result.schema.json`.

## Detailed reference: Mydea script API

`_mydea` is a global object provided by the runtime. The TypeScript declarations at the end of this section are the exact signatures.

### Network

| Member | Behavior |
| --- | --- |
| `_mydea.http.get(url, options)` | GET request. Returns `{ data, statusCode, headers }` or `{ error }`. |
| `_mydea.http.head(url, options)` | HEAD request. |
| `_mydea.http.post(url, body, options)` | POST request. Object or array bodies are sent as JSON. |
| `_mydea.http.put(url, body, options)` | PUT request. |
| `_mydea.http.patch(url, body, options)` | PATCH request. |
| `_mydea.http.delete(url, options)` | DELETE request. |
| `_mydea.http.getAll(urls, options)` | Up to 32 parallel GET requests, preserving order. |
| `_mydea.http.postAll(url, bodies, options)` | Up to 32 parallel POST requests to one URL. |

See [Account login](/documents/account-login/) for options, cookies, rate limits, and error strings.

### HTML parsing

| Member | Behavior |
| --- | --- |
| `_mydea.html.select(html, selectors, options)` | Stateless HTML/XML parser using CSS selectors. Runs one parse pass per call across all `selectors`. |

Selectors can be CSS strings or nested objects `{ css, select: { ... } }` returning matching `children` inside each element. `options.fields` accepts `"text"` (space-separated, entity-decoded, trimmed), `"lines"` (split at `<br>`), `"html"` (inner HTML), and `"attr:<name>"`. `options.limit` caps matches per selector at each level. Maximum input length is 8 MB per call. Throws an error on invalid arguments.

### Settings, state, and logging

| Member | Behavior |
| --- | --- |
| `_mydea.config` | Read a setting by name: `_mydea.config["apiKey"]`. Always text; empty string when unset. |
| `_mydea.storage.get(key)` | Returns text or `null` (synchronous). |
| `_mydea.storage.set(key, value)` | Stores text; returns `true`. |
| `_mydea.storage.remove(key)` | Removes a key. |
| `_mydea.storage.clear()` | Clears all keys for this module. |
| `_mydea.storage.keys()` | Returns a sorted array of keys. |
| `_mydea.cache.get(key)` | Returns cached text or `null` (synchronous). |
| `_mydea.cache.set(key, value, ttlSecs)` | Stores up to 65536 bytes for 1 s to 30 days. |
| `_mydea.log.debug(msg)`, `_mydea.log.info(msg)`, `_mydea.log.warn(msg)` | Writes module-scoped log lines (up to 100 lines per call). |
| `_mydea.host.has(op)` | Returns `true` if a host operation (such as `"html.select"`) is available. |

### User interface

| Member | Behavior |
| --- | --- |
| `_mydea.toastInfo(text, options)` | Shows an info toast and returns its ID. |
| `_mydea.toastWarn(text, options)` | Shows a warning toast. |
| `_mydea.toastError(text, options)` | Shows an error toast. |
| `_mydea.toastDismiss(id)` | Dismisses a toast by ID. |
| `_mydea.formatDate(value, options)` | Formats `YYYY-MM-DD`, `YYYY-MM-DD HH:mm:ss`, or ISO 8601 dates for the user's App Language and Region. |

### Host services

Each proxy requires listing its name in `capabilities.uses`:

| Member | Permission | Behavior |
| --- | --- | --- |
| `_mydea.callTMDBAPI(path, options)` | `"tmdb"` | Calls TMDB using the user's configured connection. |
| `_mydea.callTraktAPI(path, options)` | `"trakt"` | Calls Trakt using configured `clientId` and `clientSecret`. |
| `_mydea.callPMSAPI(options)` | `"pms"` | Calls the user's Plex server (built-in modules only). |

### Value helpers and errors

| Member | Behavior |
| --- | --- |
| `_mydea.fail(kind, message, details)` | Builds a typed `Error` with `mydeaKind` for `throw _mydea.fail(...)`. |
| `_mydea.text(value)` | `String(value).trim()`, or `""` for `null`/`undefined`. |
| `_mydea.intValue(value)` | Base-10 integer or `null`. |
| `_mydea.numberValue(value)` | Number or `null`. |
| `_mydea.rating(source, value)` | `{ source, value }` with string value, or `null` when empty. |
| `_mydea.compactRatings(list)` | Removes `null` items from a rating array. |
| `_mydea.absoluteURL(base, href)` | Resolves `href` against `base`; returns `""` when empty. |
| `_mydea.firstMatch(source, regex)` | Returns the first capture group of the first match, or `""`. |
| `_mydea.jsonFromScript(text)` | Parses the first balanced `{...}` JSON object in `text`, or returns `null`. |

### Shapers

| Member | Use |
| --- | --- |
| `_mydea.mediaItem(input)` | Builds a list or search item. |
| `_mydea.youtubeItem(row)` | Builds a video item from `{ videoId, title, channelTitle, publishedAt, duration, thumbnail, watchedPercent }`. Returns `null` if `videoId` is empty. |
| `_mydea.mediaDetail(input)` | Builds the return value of `metadata.movie` and `metadata.series`. Returns `null` if `title` is empty. |
| `_mydea.seasonDetail(input)` | Builds the return value of `metadata.season`. Returns `null` if `seasonNumber` is missing or both `episodes` and `people` are empty. |

### TypeScript declarations

The build inserts the declarations below from the API contract:

```ts
// Types for Mydea service scripts (schemaVersion 1).

type Json = null | boolean | number | string | Json[] | { [key: string]: Json };
type Handler = string;
type Scalar = string | number | boolean;

export type ErrorKind =
  | "failed"
  | "unauthorized"
  | "notFound"
  | "rateLimited"
  | "blocked"
  | "invalidInput"
  | "unavailable";

/** The second argument of a capability handler. */
export interface CallContext {
  schemaVersion: number;
  callId: string;
  locale: string;
  signedIn?: boolean;
  deadlineMs: number;
}

export interface ScriptMeta {
  version: string;
  id: string;
  name: string;
  author: string;
  url?: string;
  /** Without a value, the app uses the icon that the `<head>` of the page at `url` declares. */
  icon?: string;
  /** Allowed HTTP(S) hosts for requests, redirects, and playback. `example.com` includes subdomains. `*.example.com` covers subdomains only. `["*"]` permits all hosts. List sign-in sites explicitly. */
  domains: string[];
  blockRedirects?: string[];
  requiresCredential?: boolean;
  playsInBackground?: boolean;
}

/** `export const capabilities`. A capability that is not named is not available. */
export interface Capabilities {
  /** Queries inherit this poster handler. A query can name another handler or set resolveImage to null to opt out. */
  query?: boolean | { resolveImage?: Handler };
  playback?: { resolve: Handler; detail?: Handler };
  search?: SearchCapability;
  lookup?: { [name: string]: Handler };
  metadata?: MetadataCapability;
  account?: { get?: Handler; signIn?: unknown; writeBack?: boolean };
  activity?: ActivityCapability;
  subtitles?: SubtitlesCapability;
  /** The credential proxies that the script uses. The approval dialog lists them. */
  uses?: ("tmdb" | "trakt" | "pms")[];
}

export interface HttpOptions {
  /** Request headers. Every value must be a string, else the host ignores the whole object. */
  headers?: Record<string, string>;
  /** Query string values. An array repeats the name. null is skipped. Names are sorted. */
  params?: Record<string, Scalar | null | Scalar[]>;
  /** Seconds. A value over 1000 is milliseconds. Can only shorten the service time-out. */
  timeout?: number;
  /** Alias of timeout. */
  timeoutInterval?: number;
  /** Retries after a rate-limit response. 0 to 3. Default 1. */
  maxRateLimitRetries?: number;
  /** Alias of maxRateLimitRetries. */
  rateLimitRetries?: number;
  /** Use the login jar `<id>#account` and skip the short GET cache. */
  account?: boolean;
  /** Return the body as base64 text in `data`. */
  base64Data?: boolean;
  /** Alias of base64Data. */
  zlibMode?: boolean;
}

export interface HttpResponse {
  /** Parsed JSON for an object or array body. Text for every other body. */
  data: any;
  statusCode: number;
  /** Header names as the server sent them. Repeated names are joined with ", ". */
  headers: Record<string, string>;
}

/** A request that has no response (bad URL, undeclared domain, time-out, network failure). */
export interface HttpFailure {
  error: string;
}

export type HttpResult = HttpResponse | HttpFailure;
export type HttpBody = string | object | unknown[];

/** A CSS selector, or one with nested selectors that answer inside each matched element (`children`). */
export type HtmlSelector = string | { css: string; select: { [key: string]: HtmlSelector } };

export interface HtmlElement {
  text?: string;
  lines?: string[];
  html?: string;
  attrs?: { [name: string]: string };
  children?: { [key: string]: HtmlElement[] };
}

export interface MediaRating {
  source: string;
  value: string;
}

export interface MediaPerson {
  cachedProfilePath?: string | null;
  id: string;
  imdbId?: string | null;
  name: string;
  profilePath?: string | null;
  role: string;
  tmdbId?: number | null;
}

export interface MediaItemInput {
  id?: string;
  /** Item source label. Default "url". */
  sourceType?: string;
  tmdbId?: number | string;
  imdbId?: string;
  tvdbId?: string;
  letterboxId?: string;
  tomatoId?: string;
  doubanId?: string;
  title?: string;
  name?: string;
  originalTitle?: string;
  tagline?: string;
  poster?: string;
  backdrop?: string;
  releaseDate?: string;
  airDate?: string;
  /** "movie" (default), "tv" (also "show", "series"), "episode", "season", "video". */
  mediaType?: string;
  adult?: boolean;
  genreIds?: number[];
  originalLanguage?: string;
  popularity?: number;
  video?: boolean;
  videoUrl?: string;
  /** For tvlive: HTTPS logo URL on a declared domain. */
  channelLogo?: string;
  /** For tvlive: title of the current program. */
  programTitle?: string;
  /** For tvlive: Unix seconds. */
  programStart?: number;
  programEnd?: number;
  voteCount?: number;
  originCountry?: string[];
  contentRating?: string;
  rating?: string;
  ratingSource?: string;
  ratings?: MediaRating[];
  genreTitle?: string;
  /** Seconds. */
  duration?: number;
  durationText?: string;
  link?: string;
  description?: string;
  directors?: string[];
  /** Billing order, 10 names at most. */
  cast?: string[];
}

export interface MediaItem {
  id: string;
  type: string;
  tmdbId: number | null;
  imdbId?: string;
  tvdbId?: string;
  letterboxId?: string;
  tomatoId?: string;
  doubanId?: string;
  title: string;
  name?: string;
  originalTitle?: string;
  tagline?: string;
  poster?: string;
  backdrop?: string;
  releaseDate?: string;
  airDate?: string;
  mediaType: "movie" | "tv" | "episode" | "season" | "video";
  adult?: boolean;
  genreIds?: number[];
  originalLanguage?: string;
  popularity: number | null;
  video?: boolean;
  voteCount: number | null;
  originCountry?: string[];
  contentRating?: string;
  rating?: string;
  ratingSource?: string;
  ratings?: MediaRating[];
  genreTitle?: string;
  duration: number | null;
  durationText?: string;
  link: string;
  description?: string;
  directors?: string[];
  cast?: string[];
  /** Stable public stream address for a video query, or a YouTube watch URL. */
  videoUrl?: string;
  channelTitle?: string;
  isWatched?: boolean;
  viewOffset?: number;
}

export interface YoutubeRow {
  videoId: string;
  title?: string;
  channelTitle?: string;
  publishedAt?: string;
  duration?: number;
  thumbnail?: string;
  /** 0 to 100. */
  watchedPercent?: number;
}

/** `metadata.seasons`: the season number (as text) to the count of episodes. */
export type SeasonStructure = { [season: string]: number };

/** The output of `account.get` (`getAccount`). `invalid: true` is an explicit rejection of the session or the key. */
export interface AccountAnswer {
  avatar?: string | null;
  details?: string[];
  handle?: string | null;
  identity?: string | null;
  invalid?: boolean | null;
  limit?: number | null;
  message?: string | null;
  plan?: string | null;
  signedIn?: boolean | null;
  used?: number | null;
  username?: string | null;
}

/** All three handlers are necessary: one missing makes half a path, so the capability is off. */
export interface ActivityCapability {
  /** The pull handlers honor `since`: the core pulls only what changed, and asks before importing full history. */
  incremental?: boolean;
  push: string;
  /** The platform has one item for each season. */
  seasons?: boolean;
  watched: string;
  /** The platform takes the progress state (outbound only). Without it, progress is not sent. */
  watching?: string | null;
  watchlist: string;
}

export interface ActivityPage {
  items?: unknown[];
  next?: string | null;
  nextCursor?: string | null;
  total?: number | null;
}

export interface ActivityPageRequest {
  cursor: string;
  accountId?: string | null;
  limit?: number | null;
  since?: string | null;
  sinceLowerBound?: string | null;
}

export interface ActivityPushAnswer {
  ok?: boolean;
  skipped?: boolean;
  subjectId?: string | null;
}

export interface ActivityPushRequest {
  action: string;
  accountId?: string | null;
  doubanId?: string | null;
  imdbId?: string | null;
  mediaType: string;
  seasonNumber?: number | null;
  tmdbId?: number | null;
}

export interface LookupCandidate {
  image?: string | null;
  isGroup?: boolean;
  subtitle?: string | null;
  title?: string | null;
  value?: string;
}

export interface LookupRequest {
  keyword: string;
}

export interface MetadataCapability {
  /** The external identities that the module can look up (`metadataIdentities`). Empty means `tmdb`. */
  identities?: string[];
  movie?: string | null;
  season?: string | null;
  seasons?: string | null;
  series?: string | null;
}

export interface MetadataRequest {
  includePeople?: boolean | null;
  language?: string | null;
  mediaType: string;
  seasonNumber?: number | null;
  tmdbId?: number | null;
  [key: string]: unknown;
}

export interface ScriptEpisode {
  id?: number | null;
  airDate?: string | null;
  episodeNumber: number;
  name?: string | null;
  overview?: string | null;
  runtime?: number | null;
  stillPath?: string | null;
}

/** The shape of `_mydea.mediaDetail(...)`; its fields are the fields of identification. */
export interface ScriptMetadataDetail {
  /** Other titles of the work. Only `playback.detail` uses them. */
  alternativeTitles?: string[] | null;
  backdrop?: string | null;
  contentRating?: string | null;
  doubanId?: string | null;
  englishTitle?: string | null;
  genres?: string[] | null;
  imdbId?: string | null;
  lastAirDate?: string | null;
  letterboxId?: string | null;
  /** `movie` or `tv`. Only `playback.detail` uses it. */
  mediaType?: string | null;
  numberOfEpisodes?: number | null;
  numberOfSeasons?: number | null;
  originalTitle?: string | null;
  overview?: string | null;
  people?: MediaPerson[] | null;
  poster?: string | null;
  productionCompanies?: string[] | null;
  /** The ratings that the script states (`[{ source, value }]`). */
  ratings?: MediaRating[] | null;
  releaseDate?: string | null;
  runtime?: number | null;
  status?: string | null;
  tagline?: string | null;
  title: string;
  titleLogoPath?: string | null;
  tmdbId?: number | null;
  tomatoId?: string | null;
  traktId?: string | null;
  tvdbId?: string | null;
  voteAverage?: number | null;
}

/** The shape of `_mydea.seasonDetail(...)`. */
export interface ScriptSeasonDetail {
  airDate?: string | null;
  episodes?: ScriptEpisode[];
  name?: string | null;
  overview?: string | null;
  people?: MediaPerson[] | null;
  poster?: string | null;
  seasonNumber: number;
}

export interface SearchCapability {
  /** The ID of the query that performs global search (its first input parameter holds the text). */
  query: string;
  /** Override whether search requires a credential. Missing means the service value. */
  requiresCredential?: boolean | null;
  /** What the search returns. Missing means `media`. */
  type?: SearchType;
}

export type SearchType = "media" | "movie" | "tv" | "raw" | "youtube";

export interface SubtitleCandidate {
  downloads?: number | null;
  format?: string;
  hashMatch?: boolean | null;
  hearingImpaired?: boolean | null;
  id?: string;
  language?: string;
  score?: number | null;
  title?: string | null;
}

export interface SubtitleFetchRequest {
  id: string;
}

export interface SubtitleFile {
  base64?: boolean;
  data?: string;
  format?: string;
}

export interface SubtitleQuery {
  episodeNumber?: number | null;
  fileHash?: string | null;
  fileName?: string | null;
  fileSize?: number | null;
  imdbId?: string | null;
  languages: string[];
  mediaType: string;
  seasonNumber?: number | null;
  title?: string | null;
  tmdbId?: number | null;
  year?: number | null;
}

export interface SubtitlesCapability {
  fetch: string;
  search: string;
}

export interface ToastOptions {
  /** Default true. */
  autoDismiss?: boolean;
}

export interface DateFormatOptions {
  /** "none" | "short" | "medium" | "long" | "full". Default "short". */
  dateFormat?: string;
  /** Same values as dateFormat. Default "short". */
  timeFormat?: string;
  /** A date template such as "yMMMd". Wins over dateFormat and timeFormat. */
  template?: string;
}

/** The host API. A script never gets a token, key, or password. */
export interface Mydea {
  fail(kind: ErrorKind, message?: string, details?: Json): Error;
  host: {
    has(op: string): boolean;
  };
  log: {
    debug(message: string): void;
    info(message: string): void;
    warn(message: string): void;
  };
  http: {
    get(url: string, options?: HttpOptions): Promise<HttpResult>;
    head(url: string, options?: HttpOptions): Promise<HttpResult>;
    post(url: string, body?: HttpBody, options?: HttpOptions): Promise<HttpResult>;
    put(url: string, body?: HttpBody, options?: HttpOptions): Promise<HttpResult>;
    patch(url: string, body?: HttpBody, options?: HttpOptions): Promise<HttpResult>;
    delete(url: string, options?: HttpOptions): Promise<HttpResult>;
    /** Up to 32 GET requests in parallel. Same order as `urls`. A failed slot holds `{ error }`. */
    getAll(urls: string[], options?: HttpOptions): Promise<HttpResult[]>;
    /** Up to 32 POST requests to one URL. Each array item is one JSON body. */
    postAll(url: string, bodies: unknown[], options?: HttpOptions): Promise<HttpResult[]>;
  };
  html: {
    select(html: string, selectors: { [key: string]: HtmlSelector }, options?: { fields?: string[]; limit?: number }): { [key: string]: HtmlElement[] };
  };
  /** Credential proxies (require `capabilities.uses`). The script never sees the key. Result is raw JSON or `{ error }`. */
  callTMDBAPI(path: string, options?: { params?: Record<string, Scalar | null | Scalar[]> }): Promise<any>;
  callTraktAPI(path: string, options?: object): Promise<any>;
  callPMSAPI(options?: object): Promise<any>;
  /** Settings of this module, read by name. Always text. Empty text when unset. */
  config: Record<string, string>;
  /** Persistent key-value storage of this module. Synchronous. */
  storage: {
    get(key: string): string | null;
    set(key: string, value: string): boolean;
    remove(key: string): boolean;
    clear(): boolean;
    keys(): string[];
  };
  /** Profile-scoped cache of this module. Synchronous. Value up to 65536 bytes. TTL up to 30 days. */
  cache: {
    get(key: string): string | null;
    set(key: string, value: string, ttlSecs: number): boolean;
  };
  toastInfo(text: string, options?: ToastOptions): string;
  toastWarn(text: string, options?: ToastOptions): string;
  toastError(text: string, options?: ToastOptions): string;
  toastDismiss(id: string): boolean;
  formatDate(value: string, options?: DateFormatOptions): string | undefined;
  /** Trim to text. null and undefined give "". */
  text(value: unknown): string;
  intValue(value: unknown): number | null;
  numberValue(value: unknown): number | null;
  rating(source: string, value: unknown): MediaRating | null;
  compactRatings(items: (MediaRating | null)[]): MediaRating[];
  mediaItem(input: MediaItemInput): MediaItem;
  youtubeItem(row: YoutubeRow): MediaItem | null;
  mediaDetail(input: Record<string, unknown>): ScriptMetadataDetail | null;
  seasonDetail(input: Record<string, unknown>): ScriptSeasonDetail | null;
  absoluteURL(base: string, href: unknown): string;
  /** First capture group of the first match, or "". */
  firstMatch(source: string, regex: RegExp): string;
  /** Parse the first balanced JSON object in `text`. null on failure. */
  jsonFromScript(text: string): any;
}

declare global {
  const _mydea: Mydea;
}

/** A parameter object that the host gives to a query function. */
export type QueryParams = Record<string, string | boolean>;

/** A query function. One call returns one page of raw rows as an array. A `page` parameter enables paging, and a page shorter than the `count` parameter ends the list. Cursor pages `{ items, next }` are not supported. */
export type QueryFunction = (params: QueryParams, context: CallContext) => Promise<object[]> | object[];

/** The `map` function of a query. The host calls it once for each row, with a one-item array. */
export type MapFunction = (rows: [object]) => MediaItem[];

/** A `lookup` function. */
export type LookupFunction = (request: LookupRequest, context: CallContext) => Promise<LookupCandidate[]> | LookupCandidate[];

export interface PlaybackRequest { id: string; query: string }
export type PlaybackHeaders = Partial<Record<"Referer" | "Origin" | "User-Agent", string>>;
/** An episode. An entry without `url` is resolved through `playback.resolve` with its `id`. */
export interface PlaybackPlaylistEntry { id?: string; title: string; url?: string; headers?: PlaybackHeaders }
/** `url` can be omitted when the selected `playlist` entry has one. */
export interface PlaybackSource { name?: string; url?: string; headers?: PlaybackHeaders; playlist?: PlaybackPlaylistEntry[]; playlistIndex?: number }
export interface PlaybackResult { sources: PlaybackSource[] }
export type PlaybackFunction = (request: PlaybackRequest, context: CallContext) => PlaybackResult | Promise<PlaybackResult>;

export interface ResolveImageDecrypt {
  algorithm: "aes-128-cbc" | "aes-256-cbc";
  key: string;
  iv: string;
  padding?: "pkcs7" | "none";
  encoding?: "utf8" | "hex" | "base64";
}
export interface ResolveImageDescriptor {
  url: string;
  headers?: PlaybackHeaders | null;
  decrypt?: ResolveImageDecrypt | null;
}
export type ResolveImageResult = string | ResolveImageDescriptor | null;
export type ResolveImageFunction = (raw: object, context: CallContext) => ResolveImageResult | Promise<ResolveImageResult>;
```

## Detailed reference: Examples

Both examples are complete ES modules conforming to `schemaVersion: 1`. Save a file as `<Name>.js` and validate syntax before testing.

### Public video list

This module lists videos from `hackertube.org` with parameters, filters, pagination, a `map` function, and `capabilities.lookup`. It needs no credential.

```js
export const schemaVersion = 1;

export const meta = {
  description: "Videos recommended by Hacker News",
  version: "1",
  id: "videos-demo",
  name: "Videos Demo",
  author: "<your name>",
  url: "https://hackertube.org/",
  domains: ["hackertube.org"],
};

export const config = [
  { name: "requestTimeout", title: "Timeout in seconds", type: "count", defaultValue: 30 },
];

function options(pairs) {
  return pairs.map(function (pair) { return { title: pair[0], value: pair[1] }; });
}

var filters = [
  { key: "title", title: "Title", type: "text" },
  { key: "channelTitle", title: "Channel", type: "text" },
  { key: "publishedAt", title: "Published", type: "date" },
  { key: "duration", title: "Duration (sec)", type: "number" },
];

export const queries = [
  {
    function: "videos",
    title: "Videos by Filter",
    icon: "line.3.horizontal.decrease.circle",
    resultType: "youtube",
    preserveOrder: true,
    map: "mapItems",
    filters: filters,
    params: [
      {
        name: "type",
        title: "Type",
        type: "enumeration",
        enumOptions: options([["All", ""], ["Talk", "talk"], ["Tutorial", "tutorial"], ["Demo", "demo"]]),
      },
      {
        name: "sort_by",
        title: "Sort by",
        type: "enumeration",
        enumOptions: options([["Best first", ""], ["Upload date", "date"], ["View count", "views"]]),
      },
      { name: "page", title: "Page", type: "page", defaultValue: "1", collapsed: true },
      { name: "page_size", title: "Page Size", type: "count", defaultValue: "30", required: true, collapsed: true },
    ],
  },
  {
    function: "playlist",
    title: "Playlist",
    icon: "list.bullet.rectangle",
    resultType: "youtube",
    preserveOrder: true,
    map: "mapItems",
    filters: filters,
    params: [
      { name: "playlist_shortcut", title: "Playlists", type: "enumeration", shortcut: "playlist", lookup: "playlists" },
      { name: "playlist", title: "Playlist", type: "input", required: true, paste: true, placeholder: "Playlist slug" },
    ],
    variables: [{ name: "_playlist", title: "Playlist", param: "playlist" }],
    defaultTitle: "$_playlist",
  },
];

export const capabilities = {
  query: true,
  lookup: {
    playlists: "playlists",
  },
};

export const translation = {
  "Videos by Filter": { "zh-Hans": "按条件筛选的视频", "*": "Videos by Filter" },
  "Playlist": { "zh-Hans": "播放列表", "*": "Playlist" },
};

async function getJSON(path) {
  var response = await _mydea.http.get("https://hackertube.org" + path, { headers: { Accept: "application/json" } });
  if (response.error) throw new Error(response.error);
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw new Error("Request failed (HTTP " + response.statusCode + ")");
  }
  if (!Array.isArray(response.data) && (typeof response.data !== "object" || response.data === null)) {
    throw new Error("Invalid response");
  }
  return response.data;
}

function rows(list) {
  if (!Array.isArray(list)) throw new Error("Invalid response");
  return list.map(function (row) {
    row = row || {};
    return {
      videoId: row.vid,
      title: row.title,
      channelTitle: row.channel,
      publishedAt: row.published,
      duration: row.duration_s,
      thumbnail: row.thumbnail,
    };
  });
}

export async function videos(params) {
  var p = params || {};
  var size = Math.max(1, _mydea.intValue(p.page_size) || 30);
  var page = Math.max(1, _mydea.intValue(p.page) || 1);
  var args = ["offset=" + (page - 1) * size, "n=" + size];
  [["type", "type"], ["sort_by", "sort"]].forEach(function (pair) {
    var value = _mydea.text(p[pair[0]]);
    if (value) args.push(pair[1] + "=" + encodeURIComponent(value));
  });
  return rows(await getJSON("/api/list?" + args.join("&")));
}

export async function playlist(params) {
  var slug = _mydea.text((params || {}).playlist);
  if (!/^[\w-]+$/.test(slug)) throw new Error("Enter a playlist slug");
  var data = await getJSON("/api/playlist?slug=" + encodeURIComponent(slug));
  if (!data || !Array.isArray(data.videos)) throw new Error("The playlist is unavailable");
  return rows(data.videos);
}

export async function playlists() {
  return (await getJSON("/api/playlists"))
    .filter(function (p) { return p && p.slug && p.title; })
    .map(function (p) { return { value: String(p.slug), title: String(p.title) }; });
}

export function mapItems(input) {
  var row = (input || [])[0];
  if (!row || !_mydea.text(row.videoId)) return [];
  return [_mydea.youtubeItem(row)];
}
```

### Service with an API key

This module reads lists from an API that requires an API key (`capabilities.account`). Replace `api.example.com` and the endpoints with real service values.

```js
export const schemaVersion = 1;

export const meta = {
  description: "Lists from a service that needs an API key",
  version: "1",
  id: "keyed-demo",
  name: "Keyed Demo",
  author: "<your name>",
  url: "https://example.com/",
  domains: ["api.example.com"],
  requiresCredential: true,
};

export const config = [
  { name: "apiKey", title: "API Key", type: "password", required: true, placeholder: "<api-key>" },
  { name: "concurrentRequests", title: "Max Concurrency", type: "count", defaultValue: 2 },
];

export const queries = [
  {
    function: "list",
    title: "List",
    resultType: "mixed",
    cacheTtlInDays: 1,
    map: "mapItems",
    params: [
      { name: "list", title: "List", type: "input", required: true, placeholder: "user/list-name" },
    ],
  },
];

export const capabilities = {
  query: true,
  account: { get: "getAccount" },
};

async function keyedGet(path) {
  var key = _mydea.text(_mydea.config["apiKey"]);
  if (!key) throw _mydea.fail("unauthorized", "Enter your API key in the service settings.");
  var response = await _mydea.http.get("https://api.example.com" + path, {
    headers: { Authorization: "Bearer " + key, Accept: "application/json" },
  });
  if (response.error) throw new Error(response.error);
  if (response.statusCode === 401 || response.statusCode === 403) {
    throw _mydea.fail("unauthorized", "The API key is not valid.");
  }
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw new Error("Request failed (HTTP " + response.statusCode + ")");
  }
  return response.data;
}

export async function list(params) {
  var listName = _mydea.text((params || {}).list);
  if (!listName) throw new Error("Enter a list name");
  var data = await keyedGet("/v1/lists/" + listName + "/items");
  return Array.isArray(data && data.items) ? data.items : [];
}

export function mapItems(input) {
  var row = (input || [])[0] || {};
  if (!row.title) return [];
  return [_mydea.mediaItem({
    id: "keyed:" + row.id,
    sourceType: "keyed",
    title: row.title,
    mediaType: row.kind === "show" ? "tv" : "movie",
    releaseDate: row.year ? String(row.year) : undefined,
    imdbId: row.imdb_id,
    tmdbId: row.tmdb_id,
    poster: row.poster,
    link: "https://example.com/item/" + row.id,
  })];
}

export async function getAccount() {
  var key = _mydea.text(_mydea.config["apiKey"]);
  if (!key) return null;
  var response = await _mydea.http.get("https://api.example.com/v1/user", {
    headers: { Authorization: "Bearer " + key },
    timeout: 15,
  });
  if (response.error) throw new Error(response.error);
  if (response.statusCode === 401 || response.statusCode === 403) {
    return { invalid: true, message: "The API key is not valid." };
  }
  return { username: _mydea.text(response.data && response.data.username) };
}
```
