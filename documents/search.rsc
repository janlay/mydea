2:I["8c0f216c4604",[],"Children",1]
3:I["15c18cfaeeff",[],"LayoutSegmentProvider",1]
4:I["8c0f216c4604",[],"Slot",1]
5:I["593f344dc510",[],"RedirectBoundary",1]
:HL["/assets/index-CTERtbLs.css","style"]
0:{"__route":"route:/documents/search/","__interceptionContext":null,"__layoutIds":["layout:/"],"__rootLayout":"/","page:/documents/search/":"$L1","layout:/":[[[["$","link","css:/assets/index-CTERtbLs.css",{"rel":"stylesheet","precedence":"vite-rsc/importer-resources","href":"/assets/index-CTERtbLs.css","data-rsc-css-href":"/assets/index-CTERtbLs.css"}],"$undefined"],["$","html",null,{"lang":"en","children":["$","body",null,{"children":["$","$L2",null,{}]}]}]],null],"route:/documents/search/":[[["$","meta",null,{"charSet":"utf-8"}],[["$","title","0",{"children":"Search — Mydea Docs"}],["$","meta","1",{"name":"description","content":"Declare global search in capabilities.search, use lookup handlers for parameter suggestions, and understand how Mydea search works."}],["$","meta","2",{"name":"keywords","content":"Mydea,personal media workspace,Plex,Emby,Jellyfin,媒体播放器,macOS"}],["$","meta","3",{"property":"og:title","content":"Search — Mydea Docs"}],["$","meta","4",{"property":"og:description","content":"Declare global search in capabilities.search, use lookup handlers for parameter suggestions, and understand how Mydea search works."}],["$","meta","5",{"property":"og:url","content":"https://mydea.janlay.com/documents/search/"}],["$","meta","6",{"property":"og:type","content":"article"}],["$","meta","7",{"property":"article:modified_time","content":"2026-12-04"}],["$","meta","8",{"name":"twitter:card","content":"summary_large_image"}],["$","meta","9",{"name":"twitter:title","content":"Mydea — Discover, organize, play. All in one place"}],["$","meta","10",{"name":"twitter:description","content":"Build my own media universe"}],["$","meta","11",{"name":"twitter:image","content":"https://mydea.janlay.com/images/og.png"}],["$","link","12",{"rel":"shortcut icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","13",{"rel":"icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","14",{"rel":"canonical","href":"https://mydea.janlay.com/documents/search/"}],["$","link","15",{"rel":"alternate","type":"text/markdown","href":"https://mydea.janlay.com/documents/search/index.md"}]],[["$","meta","0",{"name":"viewport","content":"width=device-width, initial-scale=1"}],["$","meta","1",{"name":"theme-color","content":"#f2f0e9"}],["$","meta","2",{"name":"color-scheme","content":"light"}]]],["$","$L3",null,{"segmentMap":{"children":["documents","search"]},"children":["$","$L4",null,{"id":"layout:/","parallelSlots":"$undefined","children":["$","$L5",null,{"children":["$","$L3",null,{"segmentMap":{"children":[]},"children":["$","$L4",null,{"id":"page:/documents/search/"}]}]}]}]}]],"__layoutFlags":{"layout:/":"s"},"__artifactCompatibility":{"schemaVersion":1,"graphVersion":"app-route-graph:aoj8a4jb0vl3","deploymentVersion":"f39cccf8-0a59-4a5a-a8e0-42c1b8dc9893","appElementsSchemaVersion":1,"rscPayloadSchemaVersion":1,"rootBoundaryId":"/","renderEpoch":null}}
6:I["a7a9ba66e508",[],"SiteHeader",1]
7:I["c2747888630f",[],"default",1]
:HL["/images/github-mark.png","image"]
8:T1370,<p>An extension participates in global search by declaring <code>capabilities.search</code> and pointing it to one of its queries in <code>queries</code>.</p>
<pre><code class="language-js">export const queries = [
  {
    function: &quot;search&quot;,
    title: &quot;Search&quot;,
    resultType: &quot;mixed&quot;,
    params: [{ name: &quot;query&quot;, title: &quot;Query&quot;, type: &quot;input&quot;, required: true }],
  },
];

export const capabilities = {
  query: true,
  search: { query: &quot;search&quot;, type: &quot;media&quot; },
};

export async function search(params) {
  var keyword = _mydea.text((params || {}).query);
  if (!keyword) return [];
  // Fetch results and return MediaItem[] or raw rows mapped via `map`
  return [];
}
</code></pre>
<h2 id="declaring-capabilities-search">Declaring <code>capabilities.search</code></h2>
<table>
<thead>
<tr>
<th>Field</th>
<th>Values</th>
<th>Meaning</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>query</code></td>
<td>string (required)</td>
<td>Function ID of a query defined in <code>queries</code>. That query is automatically hidden from the Collection editor.</td>
</tr>
<tr>
<td><code>type</code></td>
<td><code>&quot;media&quot;</code>, <code>&quot;movie&quot;</code>, <code>&quot;tv&quot;</code>, <code>&quot;raw&quot;</code>, or <code>&quot;youtube&quot;</code></td>
<td>Default <code>&quot;media&quot;</code>. Determines which Search tab displays this service (<code>&quot;raw&quot;</code> and <code>&quot;youtube&quot;</code> appear in the <strong>YouTube</strong> tab; all others appear in <strong>Media</strong>).</td>
</tr>
<tr>
<td><code>requiresCredential</code></td>
<td>boolean</td>
<td>Optional override for <code>meta.requiresCredential</code> when determining whether search requires a configured key or sign-in.</td>
</tr>
</tbody>
</table>
<p>Rules for the search query:</p>
<ol>
<li>Its first <code>input</code> parameter receives the user's search text.</li>
<li>Its output matches standard query rules (<code>Row[]</code> with optional <code>map</code>, and the same <a href="/documents/queries-guide/#paging">paging</a>). Include external IDs (<code>tmdbId</code>, <code>imdbId</code>, etc.), <code>directors</code>, <code>cast</code>, and <code>ratings</code> when the search response already carries them so Mydea can merge cards and match local Catalog entries without extra requests.</li>
<li>Services whose <code>search</code> requires a missing credential are excluded from the active Search UI until configured.</li>
</ol>
<h2 id="lookup-suggestions-for-parameters">Lookup suggestions for parameters</h2>
<p>Use <code>capabilities.lookup</code> when users pick from dynamic candidates (such as people, channels, or playlists) while configuring a Collection:</p>
<pre><code class="language-js">export const capabilities = {
  query: true,
  lookup: { people: &quot;searchPeople&quot; },
};
</code></pre>
<p>Mydea calls the named handler with <code>({ keyword }, context)</code>. Return an array of <code>{ value, title, subtitle?, image?, isGroup? }</code> objects. For <code>people</code> and text parameters with <code>lookup</code>, Mydea stores both the chosen <code>value</code> and its display <code>title</code> on the Collection parameter. See <a href="/documents/queries-guide/#lookup-functions">Queries</a> for caching and candidate rules.</p>
<h2 id="how-search-works-in-mydea">How search works in Mydea</h2>
<p>Users can open global search from <strong>Search</strong> in the sidebar or from the search button in the title bar:</p>
<ul>
<li><strong>Search tabs and filters</strong>: The Search view separates <strong>Media</strong> (<code>All</code>, <code>Movies</code>, <code>TV Shows</code>) and <strong>YouTube</strong> (<code>All</code>, <code>Videos</code>, <code>Streams</code>, <code>Channels</code>, <code>Playlists</code>), with <strong>Poster</strong> and <strong>List</strong> layouts for Media results.</li>
<li><strong>Mydea Catalog</strong>: Mydea includes the local <strong>Mydea Catalog</strong> source by default to match titles already in your library with zero network requests.</li>
<li><strong>Persistent source toggles</strong>: Toggling a service pill in Search, the title-bar scope menu, or <strong>Search</strong> in <strong>Settings &gt; Services / Shares</strong> updates the same per-service <code>Allows search</code> preference. Services disabled in <strong>Connections</strong> do not appear in Search.</li>
<li><strong>Cross-service merging and Catalog priority</strong>: Results across active services merge into one card per title, showing source dots and merged ratings. Clicking a result opens the local Catalog detail if it matches an existing Catalog item (by Catalog identity or external ID); otherwise it opens a one-shot detail view without adding the item to your Catalog.</li>
<li><strong>Recent searches</strong>: Up to 20 recent queries are stored locally per tab (never synced) on the Search landing view.</li>
</ul>
1:["$","div",null,{"className":"edition docs-page locale-en","children":[["$","$L6",null,{"current":"documents","children":["$","a",null,{"aria-label":"GitHub","className":"github-link","href":"https://github.com/janlay/mydea-community","rel":"noreferrer","target":"_blank","children":[["$","img",null,{"alt":"","src":"/images/github-mark.png"}],["$","span",null,{"className":"github-link__label","children":"GitHub"}],["$","span",null,{"aria-hidden":"true","children":"↗"}]]}]}],["$","main",null,{"className":"docs-main","children":[["$","aside",null,{"className":"docs-sidebar","aria-label":"Documentation contents","children":[["$","span",null,{"className":"edition-label","children":"CONTENTS"}],[["$","div","Using Mydea",{"className":"docs-group","children":[["$","span",null,{"children":"Using Mydea"}],[["$","a","installation",{"aria-current":"$undefined","href":"/documents/installation/","children":"Install Mydea"}],["$","a","quick-setup",{"aria-current":"$undefined","href":"/documents/quick-setup/","children":"Quick setup"}],["$","a","customizing",{"aria-current":"$undefined","href":"/documents/customizing/","children":"Customizing Mydea"}]]]}],["$","div","Making and sharing",{"className":"docs-group","children":[["$","span",null,{"children":"Making and sharing"}],[["$","a","making-lists",{"aria-current":"$undefined","href":"/documents/making-lists/","children":"Make a List"}],["$","a","sharing-pages",{"aria-current":"$undefined","href":"/documents/sharing-pages/","children":"Share a Page"}],["$","a","submitting-to-community",{"aria-current":"$undefined","href":"/documents/submitting-to-community/","children":"Submit to the Community"}],["$","a","subscribing-to-pages",{"aria-current":"$undefined","href":"/documents/subscribing-to-pages/","children":"Subscribe to a Page"}]]]}],["$","div","Extension development",{"className":"docs-group","children":[["$","span",null,{"children":"Extension development"}],[["$","a","extension-basics",{"aria-current":"$undefined","href":"/documents/extension-basics/","children":"Extension development basics"}],["$","a","queries-guide",{"aria-current":"$undefined","href":"/documents/queries-guide/","children":"Queries"}],["$","a","search",{"aria-current":"page","href":"/documents/search/","children":"Search"}],["$","a","account-login",{"aria-current":"$undefined","href":"/documents/account-login/","children":"Account login"}],["$","a","subtitles",{"aria-current":"$undefined","href":"/documents/subtitles/","children":"Subtitles"}]]]}]]]}],[["$","article",null,{"className":"docs-content","children":[["$","nav",null,{"aria-label":"Breadcrumb","className":"docs-crumbs","children":["$","ol",null,{"children":[["$","li",null,{"children":["$","$L7",null,{"href":"/","children":"Mydea"}]}],["$","li",null,{"children":["$","$L7",null,{"href":"/documents/","children":"Docs"}]}],["$","li",null,{"aria-current":"page","children":"Search"}]]}]}],["$","div",null,{"className":"docs-intro","children":[["$","span",null,{"className":"edition-label","children":"Extension development"}],["$","h1",null,{"children":"Search"}],["$","p",null,{"children":"Declare global search in capabilities.search, use lookup handlers for parameter suggestions, and understand how Mydea search works."}],["$","time",null,{"dateTime":"2026-12-04","children":["Updated ","2026-12-04"]}]]}],["$","nav",null,{"aria-label":"On this page","className":"docs-toc","children":[["$","span",null,{"className":"edition-label","children":"On this page"}],["$","ol",null,{"children":[["$","li","declaring-capabilities-search",{"className":"$undefined","children":["$","a",null,{"href":"#declaring-capabilities-search","children":"Declaring capabilities.search"}]}],["$","li","lookup-suggestions-for-parameters",{"className":"$undefined","children":["$","a",null,{"href":"#lookup-suggestions-for-parameters","children":"Lookup suggestions for parameters"}]}],["$","li","how-search-works-in-mydea",{"className":"$undefined","children":["$","a",null,{"href":"#how-search-works-in-mydea","children":"How search works in Mydea"}]}]]}]]}],["$","div",null,{"className":"docs-body","dangerouslySetInnerHTML":{"__html":"$8"}}]]}],"$L9"]]}],"$La"]}]
b:I["a7a9ba66e508",[],"Mark",1]
9:["$","script",null,{"type":"application/ld+json","dangerouslySetInnerHTML":{"__html":"{\"@context\":\"https://schema.org\",\"@graph\":[{\"@type\":\"TechArticle\",\"headline\":\"Search\",\"description\":\"Declare global search in capabilities.search, use lookup handlers for parameter suggestions, and understand how Mydea search works.\",\"dateModified\":\"2026-12-04\",\"url\":\"https://mydea.janlay.com/documents/search/\",\"mainEntityOfPage\":\"https://mydea.janlay.com/documents/search/\",\"inLanguage\":\"en\",\"publisher\":{\"@type\":\"Organization\",\"name\":\"Mydea\",\"url\":\"https://mydea.janlay.com/\"}},{\"@type\":\"BreadcrumbList\",\"itemListElement\":[{\"@type\":\"ListItem\",\"position\":1,\"name\":\"Mydea\",\"item\":\"https://mydea.janlay.com/\"},{\"@type\":\"ListItem\",\"position\":2,\"name\":\"Mydea Docs\",\"item\":\"https://mydea.janlay.com/documents/\"},{\"@type\":\"ListItem\",\"position\":3,\"name\":\"Search\",\"item\":\"https://mydea.janlay.com/documents/search/\"}]}]}"}}]
a:["$","footer",null,{"className":"site-footer","children":[["$","$L7",null,{"className":"brand","href":"/","children":[["$","$Lb",null,{}],["$","span",null,{"children":"Mydea"}]]}],["$","a",null,{"className":"footer-privacy","href":"/privacy/","children":"Privacy"}],["$","a",null,{"className":"footer-privacy","href":"/terms/","children":"Terms"}],["$","a",null,{"className":"footer-privacy","href":"/support/","children":"Support"}],["$","a",null,{"className":"footer-privacy","href":"/open-source/","children":"Open Source"}],["$","span",null,{"children":"© 2026 MYDEA"}]]}]
