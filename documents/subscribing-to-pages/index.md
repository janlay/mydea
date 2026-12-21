
# Subscribe to a Page

The [Community page](https://mydea.janlay.com/community/) lists reviewed Pages, TV Shows, Extensions, and Themes. You can browse it on the web or directly inside Mydea under **Browse > Community** (or by clicking **Browse the Community** in **Pages**).

## Subscribe from Community or a URL

When you click **Subscribe** on a Community Page, it opens a `mydea:///import/page/<category>/<collection>/<language>/<path>` deep link. Manual `https://` Page URLs entered in **Pages > Import Page > Import Local File…** use the same flow. Mydea runs a three-step import wizard:

1. **Prepare**: For deep links, Mydea immediately opens the dialog, downloads the JSON package, validates its schema, and computes its SHA-256 content digest.
2. **Target Page**: Displays the publisher metadata (`title`, Collection count, `author`, `updatedAt`, `version`, `description`, `homepage`). Choose one destination:
   - **New Page**: Creates a subscribed Page with an editable title.
   - **Import into an existing Page**: Appends the package's Collections to a non-subscribed Page; each imported Collection becomes an individually subscribed Collection.
   You can also check the **15-minute bypass** toggle to import subsequent Pages during the current session with default choices without reopening the wizard.
3. **Select Collections**: Toggle which Collections start enabled, then click **Subscribe**. Unchecked Collections still import in a disabled state so you can enable them later.

Importing a local `.page.json` file never creates a subscription because there is no remote URL to re-check.

### Import individual Collections

From a Community Page detail view, each Collection also offers a single-Collection import button (`?collectionIndex=<n>`). Importing selected Collections opens a compact dialog to edit titles and pick a target Page. These Collections arrive **unsubscribed** and can be edited freely.

## How subscriptions update

During automatic background refresh (at most once per hour per source URL, using conditional HTTP requests and SHA-256 digests), Mydea checks subscribed Pages and Collections for changes:

- **Subscribed Page**: When the remote digest changes, Mydea replaces the managed Collections while preserving your Page settings (`title`, `icon`, `Page Filters`, `Show service icon`), matching Collection enable states, and local Collection order. Newly added Collections from the source appear at the end, and a toast notifies you that the Page updated.
- **Subscribed Collection**: When the source Page changes, each subscribed Collection updates to the matching Collection in the package while keeping its position and enable state. Collections added or removed in the source are not added or deleted from your Page.
- **Re-opening a Community link**: Opening a deep link for an already-subscribed Page updates it immediately (silently when triggered from the embedded Community view, or via **Update Subscription** otherwise) and refreshes the embedded Community view's `Subscribed` / `Update available` status badges.

When browsing Community inside Mydea, the embedded view reflects local subscription status (`Subscribed ✓` or `Update available`) using a read-only snapshot supplied by the app. Opening the same page in a normal web browser does not display personal subscription status.

## Manage and stop subscriptions

- **Subscribed Pages** show a `Subscribed` badge in **Pages** (hover to see the source URL). While subscribed, you can reorder or enable/disable Collections, change Page-level settings, and use `Copy to`, `Move Up` / `Move Down`, or `Refresh`. Editing Collection queries, duplicating, removing, or moving Collections into or out of a subscribed Page is locked.
- **Subscribed Collections** show a `Subscribed` badge in the Page editor. You can reorder, toggle, duplicate, copy, move, or remove them, while editing the Collection configuration itself stays locked.
- **Stop Subscription**: Open the `⋯` / context menu on a subscribed Page or Collection (or click **Stop Subscription** on the subscription banner in the Page editor) and confirm. Stopping a subscription removes only the source URL and digest; your Page and all of its Collections remain intact and become fully editable. Duplicating or exporting a subscribed Page or Collection also produces an unsubscribed copy.
