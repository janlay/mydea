
# Customizing Mydea

Mydea separates data sources from presentation. A **Page** package (`kind: "page"`) contains Page-level settings and an ordered `collections` array. Each **Collection** chooses a service and query (or container items), then sets its title, layout, filters, sorting, paging, grouping, and card design. A **List** document supplies items only; it does not define sorting or card bindings.

## Page-level UI

Page fields sit at the JSON document root. There is no `payload` wrapper.

| Field | Values | Effect |
| --- | --- | --- |
| `title` | non-empty string | Page title. Required. Cannot start with `_` or contain `/`. |
| `icon` | icon value or `null` | SF Symbol name, emoji, `builtin:<name>`, `http(s)://` image or page URL, or `gravatar:<email>`. |
| `showsCollectionServiceIcons` | boolean | Show the service icon beside each Collection title. Default `false`. |
| `contentRatingLimit` | `unrestricted`, `g`, `pg`, `pg13`, `r`, `nc17`, or `null` | Legacy package field. In the app, Content Rating Limit is configured per **Profile** in **Settings > General**. |
| `shortsVisibility` | object | Set `showsShorts`, `showsMusicShorts`, and `showsAdvertShorts` independently. |
| `originRegionFilter` | object | Set `hiddenRegion` to an ISO 3166-1 alpha-2 region code (for example `"IN"`). Empty string hides no region. Requires TMDB connected and enabled. |
| `pageFilters` | filter array | Conditions on shared Catalog fields (`title`, `originalTitle`, `genre`, `releaseDate`, `rating`, `runtime`, `streamingReleaseDate`) applied across Collections. `Libraries`, `Continue Watching`, and raw video items ignore Page filters. |
| `collections` | array | Ordered Collection definitions. Required. |

Example:

```json
{
  "schemaVersion": 2,
  "kind": "page",
  "title": "Festival Desk",
  "icon": "film",
  "showsCollectionServiceIcons": true,
  "shortsVisibility": {
    "showsShorts": false,
    "showsMusicShorts": true,
    "showsAdvertShorts": false
  },
  "originRegionFilter": { "hiddenRegion": "US" },
  "collections": []
}
```

Use `schemaVersion` `1` or `2` for a Page package. Version `2` writes only card-design changes from the service default; version `1` writes the full design list. Exports omit fields that equal their defaults and never embed Shares or credentials (`Shares` sources export as `*`).

## Collection layouts

Every Query Collection requires `title`, `layout`, `service`, and `query` unless the selected service has a fixed layout. Supported `layout` values are:

| JSON `layout` | Display name | Notes |
| --- | --- | --- |
| `carousel` / `hero` | `Carousel` | Immersive full-width backdrop carousel. Allowed only as the first Collection on a Page; moving it down converts it to `Grid - Backdrop`. |
| `grid` | `Grid - Poster` | Horizontal scrolling poster cards. Default for non-first Collections. |
| `backdrop` | `Grid - Backdrop` | Horizontal scrolling backdrop cards with title, rating, and genres. |
| `itunes` | `iTunes - Cover Flow` | Experimental 3D cover flow with reflections. Does not support Design Mode. |
| `hive` | `Hive` | Staggered hexagonal poster grid filling the window width. Adjacent Hive Collections merge seamlessly. Does not support Design Mode. |
| `film` | `Film Strip` | Horizontal scrolling 35mm film frames using backdrops. Does not support Design Mode. |
| `list` | `List` | Compact list layout (available for Container Collections). |
| `library` | `Library` | Automatic hidden layout used only by `media.library` (`Shares`) `Libraries` queries. |

YouTube Collections, `Continue Watching` (`service: "media.library"`, `query: "continue_watching"`), and the profile `Queue` (`service: "mydea"`, `query: "queue"`) have fixed layouts and ignore custom layout choices.

```json
{
  "title": "Cannes Winners",
  "layout": "grid",
  "service": "mydea",
  "query": "list",
  "params": [
    { "name": "url", "value": "https://example.com/cannes.list.json" }
  ],
  "sortBy": [["awardYear", "desc"]],
  "limit": 20
}
```

For a Mydea List Collection, `sortBy` field names match the List item keys. `limit` caps the displayed count after filters run. `queryPageSize` sets the page size, and `cacheTtlInDays` sets the Collection cache duration. `filters` and `filterMatchMode` (`all` or `any`) constrain matching items.

### Grouped List results

Mydea List Collections can bucket results by a numeric item field using `grouping`:

- `field`: numeric property key on each item.
- `buckets`: comma-separated segment starts in strictly increasing or decreasing order. The written order controls the display order. Use `,,` to auto-fill evenly spaced steps from the two preceding values (for example, `1950,1960,,2020`). Items with missing or non-numeric values join no group.
- `label`: group title template using `{start}` and `{end}` (`{end}` is empty for the largest segment). Defaults to `{start}+`. When the Collection's own `title` is empty, group titles render with primary Collection heading styling.
- `limit` becomes the maximum number of items per group.

```json
"grouping": {
  "field": "awardYear",
  "buckets": "2024,2020,2010",
  "label": "{start}–{end}"
}
```

## Collection titles and variables

`title` is the visible Collection heading. For a `mydea` List, the List document's top-level `title` fills an empty Collection title when loaded, while the Page's Collection `title` remains the presentation title.

Collection titles support runtime placeholders without mutating the stored template:

- `$service.title`, `$service.icon`, `$query.title`, `$query.icon`
- `$<param>.title`, `$<param>.icon`, `$<param>.value`
- `$<param>.selectedItem.title`, `$<param>.selectedItem.icon`, `$<param>.selectedItem.value` (for `enumeration` and `multi_select` parameters)
- `$<param>.shortcut.*` and the shorthand `$$<param>` for `$<param>.shortcut.selectedItem.title`
- Query-declared variables (such as `$_playlist` or `$channel.title`)
- Fallbacks: `${path:default}`, `${path:-default}`, and `${path:+alt}`

In the Collection editor, click the **Insert Variable (`{}`)** button next to the title field or drag any supported control directly into the title box.

## Card text and design

Use `bindings` as a publisher shorthand for the first three text rows below the artwork. Each entry can be `"Title with Year"`, `"Rating"` (case-insensitive), or a custom item field key. Mydea applies `bindings` on import and subscription when `designItems` is omitted or empty; exports never write `bindings`.

```json
"bindings": ["Title with Year", "tagline", "awardYear"]
```

For exact slot placement in a Page package, use `designItems`. Slots `1` to `4` are the four artwork corners (`1` bottom-left, `2` top-left, `3` top-right, `4` bottom-right), and slots `5` to `7` are the three detail rows below the artwork (`5` first row, `6` second row, `7` third row).

| `kind` | Allowed slots | Meaning |
| --- | --- | --- |
| `rating`, `watched`, `playable`, `quality`, `resumeRest` | Corners (`1`–`4`) or rows (`5`–`7`) | Built-in short fields. `quality` shows `Playable` with resolution (`8K`, `4K`, `1080P`, `720P`, `540P`). `resumeRest` applies to `Continue Watching` and YouTube. |
| `titleWithYear`, `showWithDate`, `episodeLine`, `sources` | Rows (`5`–`7`) | Built-in text lines. `showWithDate` and `episodeLine` apply to episodes and `Continue Watching`. `sources` applies to `Library` Collections. |
| `field` | Rows (`5`–`7`) | Custom item or service field named by `fieldKey`. |
| `empty` | Any (`1`–`7`) | Clears the default binding at that `row`. |

```json
"designItems": [
  { "row": 5, "kind": "titleWithYear", "title": "Title with Year" },
  { "row": 6, "kind": "field", "fieldKey": "tagline", "title": "Note" },
  { "row": 7, "kind": "field", "fieldKey": "awardYear", "title": "Award year" }
]
```

In schema version `2`, omit unchanged rows to keep the service default (`Rating` at bottom-left, `Playable` at top-left except `Library` services, `Watched` at top-right, `Title with Year` at row 1, and `Tagline` at row 2 on standard grids). Blank rows collapse automatically during browsing so empty lines take no vertical space.

## Appearance and Themes

Open **Settings > Appearance** to customize global colors and Collection typography, or import and export **Theme** files (`schemaVersion: 1`, `kind: "theme"`, `title`, plus optional `global`, `page`, and `collection` objects):

- **Global**: **Tint Color** (default `#03788E`) and Theme JSON import/export (shared across all Profiles).
- **Page**: Single **Page Background Color** (default `#0E1116`) with automatic text contrast and **Transition Range** (`10%`–`100%`, default `40%`) for Carousel bottom fades.
- **Collection**: Title icon visibility (`Always` or `On Hover`), icon and title colors, title font and size, vertical and horizontal spacing, **Card Size** (`60%`–`140%`), and **Text Size** (`80%`–`130%`).

## Agent checklist

1. Put Page settings and ordered `collections` at the root of a `kind: "page"` document.
2. Keep List documents focused on metadata and items; put layout, sorting, filters, grouping, and card bindings on the referencing Collection.
3. Use `row` (`1`–`4` for corners, `5`–`7` for detail rows) and `kind` inside `designItems`.
4. For List data, sort by actual item keys and bind custom properties with `kind: "field"` and `fieldKey`.
5. Never include Shares or credentials in a Page or Theme package.
