
# Submit to the Community

Community Pages, Lists, Themes, and Extensions are maintained in the separate [mydea-community repository](https://github.com/janlay/mydea-community). The website repository is rebuilt and overwritten during deployment, so all community contributions go through `mydea-community`.

Browse published items on the [Community page](https://mydea.janlay.com/community/).

## Repository structure

Community Page and List files follow a four-level path (`<category>/<collection>/<language>/<filename>`). Themes and Extensions have their own top-level directories.

```text
<community-repo>/
├── awards/
│   └── cannes/
│       ├── en/
│       │   ├── cannes-prizes.page.json
│       │   └── cannes-2026.list.json
│       └── zh-Hans/
│           └── cannes-prizes.page.json
├── extensions/
│   └── example.extension.js
└── themes/
    └── film-noir.theme.json
```

Follow these naming and path rules:

- **Categories and collections**: Top-level folders are categories (one level only, such as `awards` or `tv`). Category and collection names must match `^[a-z0-9][a-z0-9-]*$`.
- **Language directories**: Use normalized BCP-47 language codes (such as `en`, `zh-Hans`, `zh-Hant`, `ja`, `ko`).
- **File extensions**: Use `.page.json` for Pages, `.list.json` for Lists, and `.theme.json` for Themes.

## Package requirements

- **Pages (`.page.json`)**: Follow the `kind: "page"` schema in [Customizing Mydea](/documents/customizing/). Include optional publisher metadata (`author`, `version`, `updatedAt`, `description`, `tags`, `homepage`) at the document root so the Mydea import wizard displays attribution cleanly. Never include credentials or Share configurations.
- **Lists (`.list.json`)**: Follow the `kind: "list"` schema in [Make a List](/documents/making-lists/). A Page in the same `<category>/<collection>/<language>/` directory can reference a sibling List using only its bare filename (`cannes-2026.list.json`).
- **Themes (`.theme.json`)**: Declare `schemaVersion: 1`, `kind: "theme"`, `title`, and only the `global`, `page`, and `collection` keys that differ from defaults.
- **Extensions (`.extension.js`)** follow the [extension contract](/documents/extension-basics/). Submit `extensions/<id>.extension.js` with a matching `meta.id`. Set `meta.domains` to a non-empty list of lowercase hosts such as `example.com`, subdomain patterns such as `*.example.com`, or `"*"` for all HTTP(S) hosts. Omit schemes, ports, and paths. Mydea warns users about [wildcard access](/documents/account-login/#allowed-hosts). Declare credential proxies in `capabilities.uses` and never embed real credentials.

## Before opening a pull request

Read `CONTRIBUTING.md` and the existing examples in [janlay/mydea-community](https://github.com/janlay/mydea-community) before submitting a pull request. The maintainer reviews each submission and updates the published Catalogs after checks pass.
