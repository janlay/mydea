
# Share a Page

A **Page package** (`.page.json`) is a portable JSON document that stores a Page's settings and its ordered `collections` array. It describes presentation, queries, parameters, filters, sorting, and card design without embedding personal Shares or credentials.

## Export a Page

To export a Page from Mydea:

1. Open **Pages** in the sidebar.
2. Click the row's `⋯` menu (or right-click the Page row) and choose **Export**.
3. Choose a destination to save the `.page.json` file.

Mydea writes UTF-8 indented JSON with LF line endings and omits fields that match their default values.

### What stays private on export

- **No Shares or credentials**: Page packages never embed Share instances, tokens, passwords, or API keys.
- **Portable `Shares` sources**: For Collections that use the built-in `Shares` (`media.library`) service, Mydea exports `Sources` as all sources (`*`). When another user imports the Page, those Collections automatically use that user's own enabled Shares and libraries.
- **No subscription state**: Exporting a subscribed Page produces an ordinary Page package with no subscription link or digest attached.

See [Customizing Mydea](/documents/customizing/) for the complete Page JSON fields and schema versions (`1` and `2`).

## Share selected Collections

Collections do not have a standalone export file format; they travel inside Page packages. To share specific Collections from a hosted or Community `.page.json` URL, add `collectionIndex` (0-based, repeatable or comma-separated) to the `mydea://` import link:

```text
mydea:///import/page/awards/oscars/en/oscars-2026.page.json?collectionIndex=0,2
```

When a recipient opens a link with `collectionIndex`, Mydea opens the Collection import dialog so they can rename the Collections and choose which existing Page receives them. Collections imported this way arrive unsubscribed and remain freely editable. Any bare `<name>.list.json` reference inside those Collections is resolved to an absolute or Community short path at import time.

## Import a shared Page

Recipients can import a shared `.page.json` file or URL directly in Mydea:

1. Open **Pages** in the sidebar, click **Import Page**, and choose **Import Local File…**.
2. Drag or pick a local `.page.json` file, or enter an `https://` package URL (including an optional `?collectionIndex=...` query) and click **Load**.
3. Choose whether to create a new Page (editable title) or append the Collections to an existing non-subscribed Page.
4. Select which Collections start enabled, then click **Import** (for local files) or **Subscribe** (for remote URLs).

Unchecked Collections are still imported as disabled so users can turn them on later. If a Collection references a service or Share that is not configured on the recipient's device, it still imports and shows a status prompt on the Page until configured.

For List URLs referenced by a Page, see [Make a List](/documents/making-lists/). For Community subscriptions and automatic updates, see [Subscribe to a Page](/documents/subscribing-to-pages/).
