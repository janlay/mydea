
# Search

An extension participates in global search by declaring `capabilities.search` and pointing it to one of its queries in `queries`.

```js
export const queries = [
  {
    function: "search",
    title: "Search",
    resultType: "mixed",
    params: [{ name: "query", title: "Query", type: "input", required: true }],
  },
];

export const capabilities = {
  query: true,
  search: { query: "search", type: "media" },
};

export async function search(params) {
  var keyword = _mydea.text((params || {}).query);
  if (!keyword) return [];
  // Fetch results and return MediaItem[] or raw rows mapped via `map`
  return [];
}
```

## Declaring `capabilities.search`

| Field | Values | Meaning |
| --- | --- | --- |
| `query` | string (required) | Function ID of a query defined in `queries`. That query is automatically hidden from the Collection editor. |
| `type` | `"media"`, `"movie"`, `"tv"`, `"raw"`, or `"youtube"` | Default `"media"`. Determines which Search tab displays this service (`"raw"` and `"youtube"` appear in the **YouTube** tab; all others appear in **Media**). |
| `requiresCredential` | boolean | Optional override for `meta.requiresCredential` when determining whether search requires a configured key or sign-in. |

Rules for the search query:

1. Its first `input` parameter receives the user's search text.
2. Its output matches standard query rules (`Row[]` with optional `map`, and the same [paging](/documents/queries-guide/#paging)). Include external IDs (`tmdbId`, `imdbId`, etc.), `directors`, `cast`, and `ratings` when the search response already carries them so Mydea can merge cards and match local Catalog entries without extra requests.
3. Services whose `search` requires a missing credential are excluded from the active Search UI until configured.

## Lookup suggestions for parameters

Use `capabilities.lookup` when users pick from dynamic candidates (such as people, channels, or playlists) while configuring a Collection:

```js
export const capabilities = {
  query: true,
  lookup: { people: "searchPeople" },
};
```

Mydea calls the named handler with `({ keyword }, context)`. Return an array of `{ value, title, subtitle?, image?, isGroup? }` objects. For `people` and text parameters with `lookup`, Mydea stores both the chosen `value` and its display `title` on the Collection parameter. See [Queries](/documents/queries-guide/#lookup-functions) for caching and candidate rules.

## How search works in Mydea

Users can open global search from **Search** in the sidebar or from the search button in the title bar:

- **Search tabs and filters**: The Search view separates **Media** (`All`, `Movies`, `TV Shows`) and **YouTube** (`All`, `Videos`, `Streams`, `Channels`, `Playlists`), with **Poster** and **List** layouts for Media results.
- **Mydea Catalog**: Mydea includes the local **Mydea Catalog** source by default to match titles already in your library with zero network requests.
- **Persistent source toggles**: Toggling a service pill in Search, the title-bar scope menu, or **Search** in **Settings > Services / Shares** updates the same per-service `Allows search` preference. Services disabled in **Connections** do not appear in Search.
- **Cross-service merging and Catalog priority**: Results across active services merge into one card per title, showing source dots and merged ratings. Clicking a result opens the local Catalog detail if it matches an existing Catalog item (by Catalog identity or external ID); otherwise it opens a one-shot detail view without adding the item to your Catalog.
- **Recent searches**: Up to 20 recent queries are stored locally per tab (never synced) on the Search landing view.
