
# Subtitles

An extension becomes an online subtitle provider when it declares `capabilities.subtitles`. The player then shows **Search Online...** in its subtitle menu. Mydea asks every enabled provider at the same time, merges the rows, downloads the row that the user selects, and adds the file to the current playback.

```js
export const schemaVersion = 1;
export const meta = {
  id: "example-subtitles",
  name: "Example Subtitles",
  version: "1",
  author: "<your name>",
  description: "Search and download subtitles from example.com.",
  domains: ["example.com"],
};
export const config = [
  { name: "api_key", title: "API Key", type: "password", required: true },
];
export const capabilities = {
  subtitles: { search: "searchSubtitles", fetch: "fetchSubtitle" },
};

export async function searchSubtitles(query) {
  const response = await _mydea.http.get("https://api.example.com/subtitles", {
    headers: { "Api-Key": _mydea.config["api_key"] },
    params: { imdb_id: query.imdbId, season: query.seasonNumber, episode: query.episodeNumber },
  });
  if (response.error) throw _mydea.fail("unavailable", response.error);
  return (response.data.items || []).map((item) => ({
    id: String(item.fileId),
    language: item.language, // BCP 47, for example "en" or "pt-BR"
    format: "srt",
    title: item.release,
    hearingImpaired: item.sdh === true,
    downloads: item.downloads,
  }));
}

export async function fetchSubtitle(request) {
  const response = await _mydea.http.get("https://api.example.com/files/" + request.id, {
    headers: { "Api-Key": _mydea.config["api_key"] },
  });
  if (response.error || response.statusCode !== 200) throw _mydea.fail("unavailable", "download failed");
  return { format: "srt", data: response.data };
}
```

## Rules

1. Declare both handlers. A declaration without `search` or without `fetch` is not valid, and the capability stays off.
2. A subtitle provider does not need `queries`. A module that has no query but declares `subtitles` loads, and the Collection editor does not show it.
3. The **Enabled** switch of the service in **Settings > Services** decides whether the player asks the provider.
4. A call has a limit of 30 s.
5. Do not cache the download link of the site in `_mydea.storage` or `_mydea.cache`. Mydea keeps the downloaded file itself.

## `search` handler

The handler receives a `SubtitleQuery` and returns an array of `SubtitleCandidate`.

| Field | Type | Meaning |
| --- | --- | --- |
| `mediaType` | `"movie"` or `"tv"` | For `"tv"`, the IDs are the IDs of the show, and `seasonNumber` and `episodeNumber` identify the episode. |
| `title` | text or missing | The title of the work. Use it for a text search when no ID is present. |
| `year` | number or missing | The release year of the work. |
| `tmdbId` | number or missing | TMDB ID. |
| `imdbId` | text or missing | IMDb ID with the `tt` prefix. |
| `seasonNumber`, `episodeNumber` | number or missing | Only for `"tv"`. |
| `languages` | text array | BCP 47 tags in the order of preference, for example `["zh-Hans", "en"]`. Convert them to the codes of your site. |
| `fileName` | text or missing | The file name of the video. Sent only when it is a video file name. |
| `fileSize` | number or missing | The size of a local file in bytes. |
| `fileHash` | text or missing | The OpenSubtitles hash of a local file: the file size plus the 64-bit little-endian words of the first 64 KiB and of the last 64 KiB, with wrap-around, as 16 lowercase hexadecimal digits. Mydea sends it only for files on this device. |

Each `SubtitleCandidate`:

| Field | Type | Meaning |
| --- | --- | --- |
| `id` | text | Required. Mydea sends it back to `fetch` without a change. |
| `language` | text | BCP 47 tag of the subtitle. |
| `format` | text | `srt`, `ass`, `ssa`, `vtt`, or `sub`. |
| `title` | text or `null` | The release name. The player shows it below the language. |
| `hearingImpaired` | boolean or `null` | The subtitle has sounds for the hearing impaired (SDH). |
| `hashMatch` | boolean or `null` | The site matched `fileHash`. Mydea shows these rows first. |
| `downloads` | number or `null` | The download count of the site. |
| `score` | number or `null` | 0 to 1. Orders the rows of your provider. |

Mydea sorts the merged rows: hash match first, then the order of `languages`, then `score`, then `downloads`. A provider that fails is left out; the other providers still show their rows.

## `fetch` handler

The handler receives `{ id }` and returns a `SubtitleFile`.

| Field | Type | Meaning |
| --- | --- | --- |
| `format` | text | The format of the file. Missing means the `format` of the row. |
| `data` | text | The file content. |
| `base64` | boolean | `true` when `data` is Base64, for binary or non-UTF-8 content. |

After the download, Mydea:

1. Writes the file into its subtitle cache. The file stays with the item (each episode has its own files) and appears again the next time the user plays the same item. Clearing all caches removes it.
2. Detects the languages of the text. A Chinese file takes the detected script (Simplified or Traditional), because the tags of subtitle sites are often wrong. A text with two languages becomes a bilingual subtitle.
3. Shows the service name as the title of the subtitle in the player menu.

## Errors

Throw `new Error("text")` for a message that the user must read, such as a reached download limit. Use `_mydea.fail("unauthorized")` for a key or session that the site refuses, and `_mydea.fail("rateLimited", message, { retryAfterSecs })` when the site limits the rate. See [Extension basics](/documents/extension-basics/#rules-for-coding-agents).
