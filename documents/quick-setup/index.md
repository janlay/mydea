
# Quick setup

Mydea is a privacy-first media workspace. Viewing history, playback progress, watchlists, ratings, and watch time stay on your device in App Data by default. No data goes to a third party unless you connect and enable that service.

## First-run onboarding

When you open a new Profile for the first time, Mydea guides you through initial setup:

1. **Choose Language and Region**: Select your **App Language** (`English`, `Japanese`, `Korean`, `Chinese Simplified`, or `Chinese Traditional`) and **Region**. Mydea uses your Region only to fetch regional streaming availability and release charts.
2. **Walk through the introduction**: Review the six-step overview or choose **Get Started** to jump straight to the starting options. You can replay the introduction anytime from the **Help** menu.
3. **Automatic Starter Pages**: When a new Profile closes onboarding with no Pages yet, Mydea imports a set of starter Pages for your language and region (**Hot / Trending**, **Library**, **Curated**, and **This Year's Awards**).

If you ever remove all starter Pages or want to re-import them, open **Pages > Import Page > Import Starter Pages…**. Hold `Shift` during import to force-restore the bundled starter Pages.

## Choose a starting path

At the end of onboarding, or right after entering the app, pick any of these three paths:

### 1. Browse Community Pages

Open **Community** from the sidebar (`Browse` group) or click **Browse the Community** in **Pages**. Pick a Page and click **Subscribe** to import it through the import wizard.

If a Collection in the imported Page requires a service key or login that you have not configured yet, the Collection displays **Query unavailable** with a **Configure credentials** link directly to that service's settings.

### 2. Connect media servers and file shares

Open **Settings > Shares** (press `⌘,`) to connect your media library:

1. Click **Add Share** and choose **Plex Media Server**, **Emby Media Server**, **Jellyfin Server**, **Radarr**, **Sonarr**, **SMB Share**, or **WebDAV Share**.
2. Enter your server address and credentials (or sign in for Plex), choose libraries when applicable, and click **Test** to verify latency and reachability.
3. Click **Save**. The starter **Library** Page automatically includes newly enabled Shares.

### 3. Add local folders

In **Settings > Shares**, click **Add Folder** and grant access to a local directory through the system folder picker. The **Library** Page lists files from the folder automatically while identification runs in the background. To play a single video file without adding a folder, press `⌘O`.

## Configure metadata and discovery services

Open **Settings > Services** to inspect built-in services, grouped into **Requires Credential** and **Public**:

- **API keys**: Select a key-based service such as **TMDB** or **MDBList** and enter your API key. Open **Settings > General > Metadata Providers** to connect **TMDB** or **Trakt** and set the identification strategy (`Concurrent Race`, `Choose Fastest`, or `Fallback in Order`).
- **Web sign-in**: Services such as **YouTube**, **IMDb**, and **Douban** offer **Sign In** in their detail sheet, using an HTTPS sign-in page for that site only.
- **Profiles and ratings**: In **Settings > General**, manage multiple **Profiles** (with optional Touch ID or password lock on administrator profiles) and set your preferred **Ratings** order.

## Review data flow with Connections

Open **Connections** from the sidebar (`App` group) to inspect every active external service and Share as a live graph around Mydea:

- **Green inbound lines** show data entering Mydea (`Search`, `Identify`, `Watch state in`, `Watchlist in`, `Drop in`).
- **Red outbound lines** show data leaving Mydea (`Watch state out`, `Watchlist out`, `Drop out`).
- Click **Edit** (or press and hold on the graph) to block individual directions or disable an entire node. Blocking stops transfers completely instead of dropping data silently.

Next, learn how to arrange Pages, layouts, and cards in [Customizing Mydea](/documents/customizing/). For service script authors, start with [Extension development basics](/documents/extension-basics/).
