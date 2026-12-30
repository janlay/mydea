2:I["8c0f216c4604",[],"Children",1]
3:I["15c18cfaeeff",[],"LayoutSegmentProvider",1]
4:I["8c0f216c4604",[],"Slot",1]
5:I["593f344dc510",[],"RedirectBoundary",1]
:HL["/assets/index-CTERtbLs.css","style"]
0:{"__route":"route:/documents/making-lists/","__interceptionContext":null,"__layoutIds":["layout:/"],"__rootLayout":"/","page:/documents/making-lists/":"$L1","layout:/":[[[["$","link","css:/assets/index-CTERtbLs.css",{"rel":"stylesheet","precedence":"vite-rsc/importer-resources","href":"/assets/index-CTERtbLs.css","data-rsc-css-href":"/assets/index-CTERtbLs.css"}],"$undefined"],["$","html",null,{"lang":"en","children":["$","body",null,{"children":["$","$L2",null,{}]}]}]],null],"route:/documents/making-lists/":[[["$","meta",null,{"charSet":"utf-8"}],[["$","title","0",{"children":"Make a List — Mydea Docs"}],["$","meta","1",{"name":"description","content":"Create a Mydea List JSON document, configure a Mydea List Collection in the app, and bind custom fields for filtering and sorting."}],["$","meta","2",{"name":"keywords","content":"Mydea,personal media workspace,Plex,Emby,Jellyfin,媒体播放器,macOS"}],["$","meta","3",{"property":"og:title","content":"Make a List — Mydea Docs"}],["$","meta","4",{"property":"og:description","content":"Create a Mydea List JSON document, configure a Mydea List Collection in the app, and bind custom fields for filtering and sorting."}],["$","meta","5",{"property":"og:url","content":"https://mydea.janlay.com/documents/making-lists/"}],["$","meta","6",{"property":"og:type","content":"article"}],["$","meta","7",{"property":"article:modified_time","content":"2026-12-04"}],["$","meta","8",{"name":"twitter:card","content":"summary_large_image"}],["$","meta","9",{"name":"twitter:title","content":"Mydea — Discover, organize, play. All in one place"}],["$","meta","10",{"name":"twitter:description","content":"Build my own media universe"}],["$","meta","11",{"name":"twitter:image","content":"https://mydea.janlay.com/images/og.png"}],["$","link","12",{"rel":"shortcut icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","13",{"rel":"icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","14",{"rel":"canonical","href":"https://mydea.janlay.com/documents/making-lists/"}],["$","link","15",{"rel":"alternate","type":"text/markdown","href":"https://mydea.janlay.com/documents/making-lists/index.md"}]],[["$","meta","0",{"name":"viewport","content":"width=device-width, initial-scale=1"}],["$","meta","1",{"name":"theme-color","content":"#f2f0e9"}],["$","meta","2",{"name":"color-scheme","content":"light"}]]],["$","$L3",null,{"segmentMap":{"children":["documents","making-lists"]},"children":["$","$L4",null,{"id":"layout:/","parallelSlots":"$undefined","children":["$","$L5",null,{"children":["$","$L3",null,{"segmentMap":{"children":[]},"children":["$","$L4",null,{"id":"page:/documents/making-lists/"}]}]}]}]}]],"__layoutFlags":{"layout:/":"s"},"__artifactCompatibility":{"schemaVersion":1,"graphVersion":"app-route-graph:aoj8a4jb0vl3","deploymentVersion":"f39cccf8-0a59-4a5a-a8e0-42c1b8dc9893","appElementsSchemaVersion":1,"rscPayloadSchemaVersion":1,"rootBoundaryId":"/","renderEpoch":null}}
6:I["a7a9ba66e508",[],"SiteHeader",1]
7:I["c2747888630f",[],"default",1]
:HL["/images/github-mark.png","image"]
8:T254b,<p>A <strong>Mydea List</strong> is a JSON document containing metadata and an <code>items</code> array. Mydea's built-in <code>mydea</code> service (<code>list</code> query) downloads the document, filters and sorts its items, and renders them in a Collection.</p>
<p>To add a List in Mydea, open <strong>Pages</strong>, edit a Page, click <strong>Add Collection</strong>, choose <strong>Mydea</strong> as the service and <strong>List</strong> as the query, enter the list address in <strong>List</strong>, and click <strong>Load</strong>. Once loaded, Mydea fills an empty Collection title from the document's <code>title</code>, applies <code>cacheTtlInDays</code> when provided, and unlocks <strong>Filter</strong>, <strong>Sort</strong>, and custom card bindings from the item properties.</p>
<p>To control layout, sorting, filters, grouping, and card text, configure the referencing Collection. See <a href="/documents/customizing/">Customizing Mydea</a> for Page and Collection fields.</p>
<h2 id="minimal-document">Minimal document</h2>
<p><code>schemaVersion</code>, <code>kind</code>, <code>title</code>, and <code>items</code> are required. <code>kind</code> must be <code>&quot;list&quot;</code>, and <code>schemaVersion</code> must be <code>1</code>. <code>title</code> must contain at least one non-whitespace character. <code>items</code> must be an array of JSON objects.</p>
<pre><code class="language-json">{
  &quot;schemaVersion&quot;: 1,
  &quot;kind&quot;: &quot;list&quot;,
  &quot;title&quot;: &quot;Cannes Winners&quot;,
  &quot;items&quot;: [
    {
      &quot;id&quot;: &quot;tmdb:915935&quot;,
      &quot;mediaType&quot;: &quot;movie&quot;,
      &quot;title&quot;: &quot;Anatomy of a Fall&quot;,
      &quot;releaseDate&quot;: &quot;2023-05-21&quot;,
      &quot;externalIds&quot;: { &quot;tmdb&quot;: &quot;915935&quot; }
    }
  ]
}
</code></pre>
<p>Invalid JSON, a missing required field, an unsupported version or <code>kind</code>, a blank title, or a non-object item makes the document invalid.</p>
<h2 id="list-url">List URL</h2>
<p>The <code>url</code> parameter of the built-in <code>mydea</code> service (<code>list</code> query) accepts three forms:</p>
<ul>
<li>An absolute <code>http://</code> or <code>https://</code> URL with no whitespace.</li>
<li>A community short path: <code>&lt;category&gt;/&lt;collection&gt;/&lt;language&gt;/&lt;name&gt;.list.json</code>, where <code>&lt;language&gt;</code> is a normalized BCP-47 language tag.</li>
<li>A bare <code>&lt;name&gt;.list.json</code> filename when the Collection or Page is subscribed to a community source. Mydea resolves it against that source's <code>&lt;category&gt;/&lt;collection&gt;/&lt;language&gt;/</code> directory at runtime.</li>
</ul>
<p>A leading slash is allowed on relative forms and is stripped before matching. Other relative paths and GitHub Gist shorthands are rejected. Mydea sends <code>Accept: application/json</code> and follows HTTP 301/302 redirects.</p>
<h2 id="document-metadata">Document metadata</h2>
<p>These optional top-level fields carry attribution or default caching hints:</p>
<table>
<thead>
<tr>
<th>Field</th>
<th>Type</th>
<th>Use</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>author</code></td>
<td>string</td>
<td>Creator or publisher.</td>
</tr>
<tr>
<td><code>license</code></td>
<td>string</td>
<td>SPDX license identifier (for example, <code>CC-BY-NC-SA-4.0</code>).</td>
</tr>
<tr>
<td><code>homepage</code></td>
<td>URI string</td>
<td>Creator homepage.</td>
</tr>
<tr>
<td><code>server</code></td>
<td>string</td>
<td>Source service or server name.</td>
</tr>
<tr>
<td><code>updatedAt</code></td>
<td>date-time string</td>
<td>Last update timestamp (ISO 8601).</td>
</tr>
<tr>
<td><code>description</code></td>
<td>string</td>
<td>Description of the list.</td>
</tr>
<tr>
<td><code>tags</code></td>
<td>string array</td>
<td>Free-form, case-sensitive classification tags.</td>
</tr>
<tr>
<td><code>cacheTtlInDays</code></td>
<td>integer</td>
<td>Suggested cache duration in days (minimum <code>1</code>).</td>
</tr>
</tbody>
</table>
<p>Unknown top-level properties are preserved for forward compatibility.</p>
<h2 id="items">Items</h2>
<p>Each entry in <code>items</code> is a source object. Give each item a stable <code>id</code>, a <code>title</code>, and at least one supported external identity so Mydea can store and match it in the Catalog. Supply metadata directly when available; otherwise enabled metadata providers can identify the item.</p>
<table>
<thead>
<tr>
<th>Field</th>
<th>Type</th>
<th>Notes</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>id</code></td>
<td>string</td>
<td>Stable source identifier; recommended.</td>
</tr>
<tr>
<td><code>type</code></td>
<td>string</td>
<td>Source type label. Defaults to <code>mydea</code>.</td>
</tr>
<tr>
<td><code>mediaType</code></td>
<td><code>movie</code>, <code>tv</code>, <code>season</code>, <code>episode</code></td>
<td>May be inferred during identification when omitted.</td>
</tr>
<tr>
<td><code>seasonNumber</code></td>
<td>integer</td>
<td>Season number (<code>&gt;= 0</code>) for a <code>season</code> item; defaults to <code>1</code>. Titles do not select a season.</td>
</tr>
<tr>
<td><code>title</code>, <code>originalTitle</code>, <code>englishTitle</code></td>
<td>string</td>
<td>Display and alternate titles.</td>
</tr>
<tr>
<td><code>name</code></td>
<td>string</td>
<td>Parent show title for an <code>episode</code> item.</td>
</tr>
<tr>
<td><code>overview</code> / <code>description</code></td>
<td>string</td>
<td>Item synopsis; <code>description</code> is an alias for <code>overview</code>.</td>
</tr>
<tr>
<td><code>tagline</code></td>
<td>string</td>
<td>Available to filters and card bindings.</td>
</tr>
<tr>
<td><code>releaseDate</code>, <code>airDate</code></td>
<td>string</td>
<td>Release or air date (<code>YYYY</code>, <code>YYYY-MM-DD</code>, or ISO 8601). <code>releaseDate</code> supplies the year in <code>Title with Year</code>.</td>
</tr>
<tr>
<td><code>watched</code></td>
<td>boolean</td>
<td>Controls the watched indicator on cards.</td>
</tr>
<tr>
<td><code>addedDate</code></td>
<td>date-time string</td>
<td>ISO 8601 timestamp available to sorting, filtering, and card bindings.</td>
</tr>
<tr>
<td><code>duration</code></td>
<td>non-negative integer</td>
<td>Duration in seconds.</td>
</tr>
<tr>
<td><code>contentRating</code>, <code>genreTitle</code>, <code>rating</code>, <code>ratingSource</code></td>
<td>string/number</td>
<td>Display or filter metadata (<code>genreTitle</code> is comma-separated).</td>
</tr>
<tr>
<td><code>videoUrl</code></td>
<td>URI string</td>
<td>Direct video URL for immediate playback.</td>
</tr>
<tr>
<td><code>directPlaybackURL</code></td>
<td>URI string</td>
<td>External-player fallback URL.</td>
</tr>
<tr>
<td><code>playerType</code></td>
<td><code>system</code> or <code>app</code></td>
<td>Playback target (<code>system</code> or <code>app</code>).</td>
</tr>
<tr>
<td><code>posterPath</code>, <code>backdropPath</code>, <code>titleLogoPath</code></td>
<td>URI strings</td>
<td>Artwork URLs. Artwork fields never restrict the Collection layout at configuration time.</td>
</tr>
<tr>
<td><code>externalIds</code></td>
<td>object</td>
<td>Map of supported provider IDs; see below.</td>
</tr>
<tr>
<td><code>tmdbId</code>, <code>imdbId</code>, <code>tvdbId</code></td>
<td>integer/string</td>
<td>Shorthand external IDs (<code>tmdbId</code> is an integer; <code>imdbId</code> and <code>tvdbId</code> are strings).</td>
</tr>
<tr>
<td><code>season</code>, <code>episode</code></td>
<td>non-negative integer</td>
<td>Season and episode numbers when applicable.</td>
</tr>
<tr>
<td><code>people</code></td>
<td>object array</td>
<td>People with <code>id</code>, <code>name</code>, and <code>role</code>; optional <code>tmdbId</code>, <code>imdbId</code>, and <code>profilePath</code> fields are supported.</td>
</tr>
</tbody>
</table>
<p>Other item properties may be strings, numbers, booleans, objects, arrays, or <code>null</code>. Mydea keeps them as custom properties so Collections can filter, sort, group, or bind card rows to them. When all items declare the same <code>mediaType</code>, the Collection filter editor locks the target type to that media type automatically.</p>
<h3 id="external-ids">External IDs</h3>
<p><code>externalIds</code> maps supported provider keys (<code>plex</code>, <code>tmdb</code>, <code>imdb</code>, <code>tvdb</code>, <code>trakt</code>, <code>douban</code>, <code>letterboxd</code>, <code>rottentomatoes</code>) to string identifiers. At least one supported ID allows Catalog storage. The shorthand fields <code>tmdbId</code>, <code>imdbId</code>, and <code>tvdbId</code> are also accepted.</p>
<pre><code class="language-json">&quot;externalIds&quot;: {
  &quot;tmdb&quot;: &quot;915935&quot;,
  &quot;imdb&quot;: &quot;tt10370710&quot;
}
</code></pre>
<h2 id="publishing-checklist">Publishing checklist</h2>
<ol>
<li>Serve UTF-8 JSON at a stable HTTP(S) address or publish it in a Community collection folder.</li>
<li>Include <code>schemaVersion: 1</code>, <code>kind: &quot;list&quot;</code>, a non-blank <code>title</code>, and an <code>items</code> array of objects.</li>
<li>Give each item a stable <code>id</code> or supported external ID, plus <code>mediaType</code> when known.</li>
<li>Keep custom item properties consistent across entries when Collections will filter, sort, group, or bind them.</li>
<li>Set <code>updatedAt</code> and <code>cacheTtlInDays</code> so clients understand freshness.</li>
</ol>
1:["$","div",null,{"className":"edition docs-page locale-en","children":[["$","$L6",null,{"current":"documents","children":["$","a",null,{"aria-label":"GitHub","className":"github-link","href":"https://github.com/janlay/mydea-community","rel":"noreferrer","target":"_blank","children":[["$","img",null,{"alt":"","src":"/images/github-mark.png"}],["$","span",null,{"className":"github-link__label","children":"GitHub"}],["$","span",null,{"aria-hidden":"true","children":"↗"}]]}]}],["$","main",null,{"className":"docs-main","children":[["$","aside",null,{"className":"docs-sidebar","aria-label":"Documentation contents","children":[["$","span",null,{"className":"edition-label","children":"CONTENTS"}],[["$","div","Using Mydea",{"className":"docs-group","children":[["$","span",null,{"children":"Using Mydea"}],[["$","a","installation",{"aria-current":"$undefined","href":"/documents/installation/","children":"Install Mydea"}],["$","a","quick-setup",{"aria-current":"$undefined","href":"/documents/quick-setup/","children":"Quick setup"}],["$","a","customizing",{"aria-current":"$undefined","href":"/documents/customizing/","children":"Customizing Mydea"}]]]}],["$","div","Making and sharing",{"className":"docs-group","children":[["$","span",null,{"children":"Making and sharing"}],[["$","a","making-lists",{"aria-current":"page","href":"/documents/making-lists/","children":"Make a List"}],["$","a","sharing-pages",{"aria-current":"$undefined","href":"/documents/sharing-pages/","children":"Share a Page"}],["$","a","submitting-to-community",{"aria-current":"$undefined","href":"/documents/submitting-to-community/","children":"Submit to the Community"}],["$","a","subscribing-to-pages",{"aria-current":"$undefined","href":"/documents/subscribing-to-pages/","children":"Subscribe to a Page"}]]]}],["$","div","Extension development",{"className":"docs-group","children":[["$","span",null,{"children":"Extension development"}],[["$","a","extension-basics",{"aria-current":"$undefined","href":"/documents/extension-basics/","children":"Extension development basics"}],["$","a","queries-guide",{"aria-current":"$undefined","href":"/documents/queries-guide/","children":"Queries"}],["$","a","search",{"aria-current":"$undefined","href":"/documents/search/","children":"Search"}],["$","a","account-login",{"aria-current":"$undefined","href":"/documents/account-login/","children":"Account login"}],["$","a","subtitles",{"aria-current":"$undefined","href":"/documents/subtitles/","children":"Subtitles"}]]]}]]]}],[["$","article",null,{"className":"docs-content","children":[["$","nav",null,{"aria-label":"Breadcrumb","className":"docs-crumbs","children":["$","ol",null,{"children":[["$","li",null,{"children":["$","$L7",null,{"href":"/","children":"Mydea"}]}],["$","li",null,{"children":["$","$L7",null,{"href":"/documents/","children":"Docs"}]}],["$","li",null,{"aria-current":"page","children":"Make a List"}]]}]}],["$","div",null,{"className":"docs-intro","children":[["$","span",null,{"className":"edition-label","children":"Making and sharing"}],["$","h1",null,{"children":"Make a List"}],["$","p",null,{"children":"Create a Mydea List JSON document, configure a Mydea List Collection in the app, and bind custom fields for filtering and sorting."}],["$","time",null,{"dateTime":"2026-12-04","children":["Updated ","2026-12-04"]}]]}],["$","nav",null,{"aria-label":"On this page","className":"docs-toc","children":[["$","span",null,{"className":"edition-label","children":"On this page"}],["$","ol",null,{"children":[["$","li","minimal-document",{"className":"$undefined","children":["$","a",null,{"href":"#minimal-document","children":"Minimal document"}]}],["$","li","list-url",{"className":"$undefined","children":["$","a",null,{"href":"#list-url","children":"List URL"}]}],["$","li","document-metadata",{"className":"$undefined","children":["$","a",null,{"href":"#document-metadata","children":"Document metadata"}]}],["$","li","items",{"className":"$undefined","children":["$","a",null,{"href":"#items","children":"Items"}]}],["$","li","external-ids",{"className":"is-sub","children":["$","a",null,{"href":"#external-ids","children":"External IDs"}]}],["$","li","publishing-checklist",{"className":"$undefined","children":["$","a",null,{"href":"#publishing-checklist","children":"Publishing checklist"}]}]]}]]}],["$","div",null,{"className":"docs-body","dangerouslySetInnerHTML":{"__html":"$8"}}]]}],"$L9"]]}],"$La"]}]
b:I["a7a9ba66e508",[],"Mark",1]
9:["$","script",null,{"type":"application/ld+json","dangerouslySetInnerHTML":{"__html":"{\"@context\":\"https://schema.org\",\"@graph\":[{\"@type\":\"TechArticle\",\"headline\":\"Make a List\",\"description\":\"Create a Mydea List JSON document, configure a Mydea List Collection in the app, and bind custom fields for filtering and sorting.\",\"dateModified\":\"2026-12-04\",\"url\":\"https://mydea.janlay.com/documents/making-lists/\",\"mainEntityOfPage\":\"https://mydea.janlay.com/documents/making-lists/\",\"inLanguage\":\"en\",\"publisher\":{\"@type\":\"Organization\",\"name\":\"Mydea\",\"url\":\"https://mydea.janlay.com/\"}},{\"@type\":\"BreadcrumbList\",\"itemListElement\":[{\"@type\":\"ListItem\",\"position\":1,\"name\":\"Mydea\",\"item\":\"https://mydea.janlay.com/\"},{\"@type\":\"ListItem\",\"position\":2,\"name\":\"Mydea Docs\",\"item\":\"https://mydea.janlay.com/documents/\"},{\"@type\":\"ListItem\",\"position\":3,\"name\":\"Make a List\",\"item\":\"https://mydea.janlay.com/documents/making-lists/\"}]}]}"}}]
a:["$","footer",null,{"className":"site-footer","children":[["$","$L7",null,{"className":"brand","href":"/","children":[["$","$Lb",null,{}],["$","span",null,{"children":"Mydea"}]]}],["$","a",null,{"className":"footer-privacy","href":"/privacy/","children":"Privacy"}],["$","a",null,{"className":"footer-privacy","href":"/terms/","children":"Terms"}],["$","a",null,{"className":"footer-privacy","href":"/support/","children":"Support"}],["$","a",null,{"className":"footer-privacy","href":"/open-source/","children":"Open Source"}],["$","span",null,{"children":"© 2026 MYDEA"}]]}]
