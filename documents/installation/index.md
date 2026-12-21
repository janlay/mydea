
# Install Mydea

Mydea is an Apple multi-platform application powered by a shared core. The public beta currently targets macOS through TestFlight.

## Platforms and requirements

| Platform | Minimum OS | Status | Notes |
| --- | --- | --- | --- |
| macOS | macOS 15.0 (Apple Silicon) | Public beta | Full Page and Collection designer, Share configuration, windowed player, keyboard shortcuts, and advanced playback settings. |
| iOS and iPadOS | iOS / iPadOS 18.0 | In development | Browsing, search, media detail, playback, Continue Watching, and touch-adapted Page and Collection editing. Uses the same bundle ID (`com.janlay.mydea`). |
| tvOS | tvOS 18.0 | Planned | Focus-driven lean-back browsing and playback without complex form editing or embedded web views. |
| Android | Android 8.0 (API 26) | Planned | Phone, tablet, and Android TV support. |

Install the macOS beta from the [Mydea TestFlight invitation](https://testflight.apple.com/join/wGcps6Tw). The app runs in the macOS App Sandbox with no built-in telemetry or user account system.

## URL Scheme (`mydea://`)

Mydea registers the `mydea://` URL scheme. Other apps and scripts can open a Page, a media item, a lookup, a player action, or a Community import link. Encode spaces and reserved characters in path segments.

| Link | Action and parameters |
| --- | --- |
| `mydea:///` or `mydea:///page` | Open the first Page. |
| `mydea:///page/<page_name>` | Open the named Page. `_default` means the first Page. Page names are case-insensitive. |
| `mydea:///page/<page_name>/settings` | Open Page settings for that Page. |
| `mydea:///page/<page_name>/collection/new` | Create a Collection on the target Page. Optional query keys: `title`, `service`, `query`, `type` (`query` or `container`), `layout`, `limit`, `pageSize`, `cache`, and `p.<name>` for query parameters. |
| `mydea:///movie/<id>` or `mydea:///tv/<id>` | Open a movie or TV show. TV links can add `/s/<season>` and `/e/<episode>`. `/show` is optional. Use a Catalog ID or `<provider>/<external_id>` (for example, `/movie/imdb/tt0033467`). |
| `mydea:///movie/<id>/play` or `mydea:///tv/<id>/play` | Open the item and start playback in parallel. TV links can include season and episode segments. Add `?audioMode=1` to start in audio mode. |
| `mydea:///lookup?<provider>=<id>` | Find a local Catalog item by its first non-empty external ID parameter. Supported keys: `tmdb`, `imdb`, `tvdb`, `trakt`, `douban`, `letterboxd`, `rottentomatoes`. |
| `mydea:///player/seek?position=<seconds>` | Seek in the active player. Unsigned numbers are absolute seconds. Prefixed `+` or `-` values are relative offsets. |
| `mydea:///play/last` | Replay the last built-in player item or YouTube video from its resume position. |
| `mydea:///import/page/<category>/<collection>/<language>/<path>` | Import a Community Page package. Add `?collectionIndex=0,2` (0-based) to import selected Collections as unsubscribed copies. |
| `mydea:///import/theme/<path>` | Import a Community Theme file. |

Mydea creates Catalog entries lazily when you browse, identify, or sync a title. A `/lookup` or external ID link matches items that already exist in your local Catalog.

When a `/play` deep link launches Mydea while the main window is closed, Mydea opens in standalone player mode and exits when the player closes. Press `⌘,` or click the Dock icon to open the main window and return to normal mode. Links that fail to parse or resolve write an `ERROR` log entry (and show a local notification) without changing the current screen.

## Widgets, Siri, and Shortcuts

- **Widgets**: Small and medium **Watching** widgets are available on macOS and iOS. They display the active profile's playback queue and Continue Watching poster, with a direct play/pause button.
- **Siri and Shortcuts**: Siri supports "Play Mydea" to resume the active player or start the profile queue. Shortcuts includes actions to play, pause, stop, and check whether playback is active.
- **Player shortcuts (macOS)**: Press `Space` to play or pause, arrow keys to seek, `M` to mute, `[` and `]` to adjust speed, `F` or `Enter` for full screen, `⇧←` and `⇧→` to jump to the previous or next subtitle cue, `⌘O` to open a local file, and `⌘,` to open Settings.

After installation, continue to [Quick setup](/documents/quick-setup/).
