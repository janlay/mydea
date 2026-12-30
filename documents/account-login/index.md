
# Account login

Extensions can authenticate users with API keys (`config` parameters of type `password`) or website cookie sessions (`signIn` plus `capabilities.account`). Users manage keys, sign-in sessions, and service permissions in **Settings > Services** and **Connections**.

## Detailed reference: Networking and accounts

A module reaches the network only through `_mydea.http` (or credential proxies authorized in `capabilities.uses`). The host validates every request against `meta.domains` and user connection switches.

### Requests

Available async methods are `get`, `head`, `post`, `put`, `patch`, and `delete`:

```js
var response = await _mydea.http.get("https://api.example.com/items", {
  params: { page: 2, tag: ["a", "b"] },
  headers: { Accept: "application/json" },
  timeout: 15,
});
```

1. `get(url, options)`, `head(url, options)`, `delete(url, options)`.
2. `post(url, body, options)`, `put(url, body, options)`, `patch(url, body, options)`.

#### Options

| Option | Meaning |
| --- | --- |
| `params` | Query string values. Arrays repeat the parameter name. `null` is omitted. Names are sorted. Booleans and numbers convert to text. |
| `headers` | Request headers. Every value must be a string; non-string values cause the host to ignore the header map. |
| `timeout` | Seconds (values over `1000` are treated as milliseconds). Can only shorten the service time-out (`timeoutInterval` is an alias). |
| `maxRateLimitRetries` | Retries after a rate-limit response (`0`–`3`, default `1`; `rateLimitRetries` is an alias). |
| `account` | `true` uses the `<id>#account` cookie jar and bypasses the 60 s GET cache. See [Web sign-in](#web-sign-in). |
| `base64Data` | `true` returns the response body as base64 text in `data` (`zlibMode` is an alias). |

#### Body and response

1. String bodies are sent verbatim; objects and arrays are serialized as JSON with `Content-Type: application/json` unless already set.
2. Responses return `{ data, statusCode, headers }`. JSON objects and arrays are parsed into `data`; other bodies return text.
3. Transport failures return `{ error: "text" }` without throwing:

| `error` text | Cause |
| --- | --- |
| `Invalid URL: <url>` | The URL failed to parse. |
| `Domain not declared: <host>` | The host is missing from `meta.domains`. |
| `Redirected domain not declared` | A redirect targeted an undeclared host. |
| `Request timed out` | The request exceeded its time-out. |
| `Batch exceeds 32 requests` | A batch exceeded 32 items. |
| `cancelled` | The caller cancelled the operation. |

```js
async function getJSON(url) {
  var response = await _mydea.http.get(url, { headers: { Accept: "application/json" } });
  if (response.error) throw new Error(response.error);
  if (response.statusCode < 200 || response.statusCode >= 300) {
    throw new Error("Request failed (HTTP " + response.statusCode + ")");
  }
  return response.data;
}
```

#### Batches

`_mydea.http.getAll(urls, options)` and `_mydea.http.postAll(url, bodies, options)` run up to 32 requests in parallel, returning results in input order with `{ error }` in failed slots. Concurrency respects the service's **Max Concurrency** (`1`–`60`, default `4`), and the batch waits up to 55 s.

### Allowed hosts

Set `domains` in `export const meta` to cover HTTP and HTTPS requests, redirect targets, and stream URLs. Include the CDN hosts used by videos and playlists.

| Declaration | Allowed hosts |
| --- | --- |
| `domains: ["example.com"]` | `example.com` and all its subdomains |
| `domains: ["*.example.com"]` | Subdomains such as `video.example.com` only |
| `domains: ["*"]` | Any host over HTTP or HTTPS |

Use the narrowest list that works. A standalone `"*"` anywhere in the array allows all hosts. Mydea warns users about either wildcard during installation and when an update adds wildcard access. Switching to `["*"]` requires approval. Switching back to specific hosts alone does not.

An empty or omitted list grants no hosts. A self-hosted service can still send requests to the host in its `endpoint` setting.

**Sign-in and credentials.** The global wildcard grants no sign-in cookies or credential proxies. For example, if the extension needs arbitrary stream hosts and signs in to `example.com`, use `domains: ["*", "example.com"]` with `signIn.cookieDomains: ["example.com"]`. Declare credential proxies separately in `capabilities.uses`.

### What the host adds

1. **User-Agent**: Every script service automatically gets a **User-Agent** setting (defaulting to the platform's browser agent) and an **Append** toggle. Script-provided `User-Agent` headers take precedence. This does not apply to [playback streams](/documents/queries-guide/#online-video).
2. **Referer**: Sets the Collection's list URL as `Referer` when not provided by the script.
3. **Cookies**: Maintains a persistent cookie jar per module (`<id>` or `<id>#account`).
4. **Short cache**: Non-account `GET` responses are cached in memory for 60 s (`POST` is never cached). Sign-in/sign-out clears this cache.
5. **Rate limits**: Pauses the service queue on rate-limit responses and retries up to `maxRateLimitRetries`.
6. **Web challenges**: Automatically detects JS challenge pages (such as Cloudflare or WAF challenges), solves them in an off-screen web view, merges cookies, and retries.
7. **Service and Connections switches**: If the user disables the service in **Settings > Services** or **Connections**, requests fail immediately with the disable reason.

### Settings, concurrency, and time-out

Declare service-level settings in `export const config`:

```js
export const config = [
  { name: "apiKey", title: "API Key", type: "password", required: true },
  { name: "concurrentRequests", title: "Max Concurrency", type: "count", defaultValue: 4 },
  { name: "requestTimeout", title: "Timeout in seconds", type: "count", defaultValue: 30 },
];
```

`userAgent`, `replaceCookies`, and `requestTimeout` are injected automatically for every script service by the app (you may declare them in `config` only to customize titles, defaults, or `required`). Settings save automatically in **Settings > Services** on blur or control change.

### Credentials

#### API key

1. Declare the key in `config` with `type: "password"` and `required: true`.
2. Set `requiresCredential: true` in `meta` (or on individual queries and `capabilities.search`).
3. Read `_mydea.config["apiKey"]` at call time; never log or store keys in code.

```js
var key = _mydea.text(_mydea.config["apiKey"]);
if (!key) throw _mydea.fail("unauthorized", "Enter your API key in the service settings.");
var response = await _mydea.http.get("https://api.example.com/v1/lists", {
  headers: { Authorization: "Bearer <api-key>", Accept: "application/json" },
});
```

In this snippet, `<api-key>` stands for the `key` variable; build the real header dynamically from `key` in code.

#### How Mydea gates missing credentials

1. Services where `meta.requiresCredential` is `true`, any query has `requiresCredential: true`, or `signIn` is declared appear in the **Requires Credential** group in **Settings > Services**; others appear in **Public**.
2. Before reading any cache or sending requests, Mydea checks that every required `config` parameter is non-empty and any `signIn` module has an active session.
3. Collections whose queries lack required credentials display **Query unavailable** with a **Configure credentials** link straight to the service settings. When the user supplies the key or signs in, blocked Collections reload automatically.

#### Check the account

Export `getAccount` and register it in `capabilities.account.get` so **Settings > Services** can display account status, avatar, plan, quota, and latency:

| Return value | Meaning |
| --- | --- |
| `{ username, handle?, avatar?, plan?, used?, limit?, details? }` | Signed in. `username` must be non-empty; `avatar` must be `https://`. |
| `{ signedIn: false }` | No active session. |
| `{ invalid: true, message? }` | Site rejected the API key or session (`message` in English). |
| `null` | Treated as a failed check. |

Throw `new Error(...)` on network errors rather than returning `{ signedIn: false }`; failed checks do not overwrite the stored sign-in state. Handlers can also throw `_mydea.fail("unauthorized", "...")` to mark an account invalid immediately.

```js
export const capabilities = {
  query: true,
  account: { get: "getAccount" },
};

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

### Web sign-in

Modules for websites that use cookie login declare `signIn` and wire both `get` and `signIn` in `capabilities.account`:

```js
export const signIn = {
  url: "https://example.com/login",
  cookieDomains: ["example.com"],
  sessionCookies: ["session_id"],
  clearDomains: ["example.com"],
  jar: "service",
};

export const capabilities = {
  query: true,
  account: { get: "getAccount", signIn: signIn },
};
```

| Field | Meaning |
| --- | --- |
| `url` | Required `https://` sign-in page URL. |
| `cookieDomains` | Each cookie domain must match a site or contain a host listed in [allowed hosts](#allowed-hosts). A standalone `"*"` cannot satisfy this rule. |
| `sessionCookies` | Required cookie names proving an active session. |
| `clearDomains` | Domains cleared on **Sign Out**. Defaults to `cookieDomains`. |
| `jar` | `"service"` (all module requests send cookies) or `"account"` (only requests with `{ account: true }` send cookies). |

In **Settings > Services**, users see **Sign In** and **Sign Out** in the service detail view. The sign-in sheet always displays the current host over HTTPS, closes automatically once a session cookie appears, and stores sessions per Profile. Users can also paste a manual `Cookie` header into **Replace Cookies** as a fallback.

### Storage and cache

`_mydea.storage` persists small module-private string values across restarts (`get`, `set`, `remove`, `clear`, `keys`). `_mydea.cache` provides profile-scoped ephemeral caching (`get`, `set(key, value, ttlSecs)`, max 65536 bytes, TTL up to 30 days).

### Messages and host services

- `_mydea.toastInfo`, `_mydea.toastWarn`, `_mydea.toastError`, and `_mydea.toastDismiss` display non-blocking app notifications only for actionable user messages.
- `_mydea.callTMDBAPI`, `_mydea.callTraktAPI`, and `_mydea.callPMSAPI` proxy requests using the user's configured connections when permitted by `capabilities.uses`. Never pass raw credentials to scripts.

### Block pages

Declare redirect hosts that signify a hard block or verification wall in `blockRedirects`, or throw `_mydea.fail("blocked", "...")` directly:

```js
export const blockRedirects = ["sec.example.com"];
```

When a request hits a block redirect or throws `_mydea.fail("blocked")`, the Collection keeps any existing or stale cached cards visible, displays a retrying status, and retries in the background after 15 s, 30 s, and 60 s before surfacing an error.
