2:I["8c0f216c4604",[],"Children",1]
3:I["15c18cfaeeff",[],"LayoutSegmentProvider",1]
4:I["8c0f216c4604",[],"Slot",1]
5:I["593f344dc510",[],"RedirectBoundary",1]
:HL["/assets/index-CTERtbLs.css","style"]
0:{"__route":"route:/documents/subtitles/","__interceptionContext":null,"__layoutIds":["layout:/"],"__rootLayout":"/","page:/documents/subtitles/":"$L1","layout:/":[[[["$","link","css:/assets/index-CTERtbLs.css",{"rel":"stylesheet","precedence":"vite-rsc/importer-resources","href":"/assets/index-CTERtbLs.css","data-rsc-css-href":"/assets/index-CTERtbLs.css"}],"$undefined"],["$","html",null,{"lang":"en","children":["$","body",null,{"children":["$","$L2",null,{}]}]}]],null],"route:/documents/subtitles/":[[["$","meta",null,{"charSet":"utf-8"}],[["$","title","0",{"children":"Subtitles — Mydea Docs"}],["$","meta","1",{"name":"description","content":"Declare capabilities.subtitles to add an online subtitle provider to the Mydea player, with the search and fetch handler contracts."}],["$","meta","2",{"name":"keywords","content":"Mydea,personal media workspace,Plex,Emby,Jellyfin,媒体播放器,macOS"}],["$","meta","3",{"property":"og:title","content":"Subtitles — Mydea Docs"}],["$","meta","4",{"property":"og:description","content":"Declare capabilities.subtitles to add an online subtitle provider to the Mydea player, with the search and fetch handler contracts."}],["$","meta","5",{"property":"og:url","content":"https://mydea.janlay.com/documents/subtitles/"}],["$","meta","6",{"property":"og:type","content":"article"}],["$","meta","7",{"property":"article:modified_time","content":"2026-12-22"}],["$","meta","8",{"name":"twitter:card","content":"summary_large_image"}],["$","meta","9",{"name":"twitter:title","content":"Mydea — Discover, organize, play. All in one place"}],["$","meta","10",{"name":"twitter:description","content":"Build my own media universe"}],["$","meta","11",{"name":"twitter:image","content":"https://mydea.janlay.com/images/og.png"}],["$","link","12",{"rel":"shortcut icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","13",{"rel":"icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","14",{"rel":"canonical","href":"https://mydea.janlay.com/documents/subtitles/"}],["$","link","15",{"rel":"alternate","type":"text/markdown","href":"https://mydea.janlay.com/documents/subtitles/index.md"}]],[["$","meta","0",{"name":"viewport","content":"width=device-width, initial-scale=1"}],["$","meta","1",{"name":"theme-color","content":"#f2f0e9"}],["$","meta","2",{"name":"color-scheme","content":"light"}]]],["$","$L3",null,{"segmentMap":{"children":["documents","subtitles"]},"children":["$","$L4",null,{"id":"layout:/","parallelSlots":"$undefined","children":["$","$L5",null,{"children":["$","$L3",null,{"segmentMap":{"children":[]},"children":["$","$L4",null,{"id":"page:/documents/subtitles/"}]}]}]}]}]],"__layoutFlags":{"layout:/":"s"},"__artifactCompatibility":{"schemaVersion":1,"graphVersion":"app-route-graph:aoj8a4jb0vl3","deploymentVersion":"f39cccf8-0a59-4a5a-a8e0-42c1b8dc9893","appElementsSchemaVersion":1,"rscPayloadSchemaVersion":1,"rootBoundaryId":"/","renderEpoch":null}}
6:I["a7a9ba66e508",[],"SiteHeader",1]
7:I["c2747888630f",[],"default",1]
:HL["/images/github-mark.png","image"]
8:T1e72,<p>An extension becomes an online subtitle provider when it declares <code>capabilities.subtitles</code>. The player then shows <strong>Search Online...</strong> in its subtitle menu. Mydea asks every enabled provider at the same time, merges the rows, downloads the row that the user selects, and adds the file to the current playback.</p>
<pre><code class="language-js">export const schemaVersion = 1;
export const meta = {
  id: &quot;example-subtitles&quot;,
  name: &quot;Example Subtitles&quot;,
  version: &quot;1&quot;,
  author: &quot;&lt;your name&gt;&quot;,
  description: &quot;Search and download subtitles from example.com.&quot;,
  domains: [&quot;example.com&quot;],
};
export const config = [
  { name: &quot;api_key&quot;, title: &quot;API Key&quot;, type: &quot;password&quot;, required: true },
];
export const capabilities = {
  subtitles: { search: &quot;searchSubtitles&quot;, fetch: &quot;fetchSubtitle&quot; },
};

export async function searchSubtitles(query) {
  const response = await _mydea.http.get(&quot;https://api.example.com/subtitles&quot;, {
    headers: { &quot;Api-Key&quot;: _mydea.config[&quot;api_key&quot;] },
    params: { imdb_id: query.imdbId, season: query.seasonNumber, episode: query.episodeNumber },
  });
  if (response.error) throw _mydea.fail(&quot;unavailable&quot;, response.error);
  return (response.data.items || []).map((item) =&gt; ({
    id: String(item.fileId),
    language: item.language, // BCP 47, for example &quot;en&quot; or &quot;pt-BR&quot;
    format: &quot;srt&quot;,
    title: item.release,
    hearingImpaired: item.sdh === true,
    downloads: item.downloads,
  }));
}

export async function fetchSubtitle(request) {
  const response = await _mydea.http.get(&quot;https://api.example.com/files/&quot; + request.id, {
    headers: { &quot;Api-Key&quot;: _mydea.config[&quot;api_key&quot;] },
  });
  if (response.error || response.statusCode !== 200) throw _mydea.fail(&quot;unavailable&quot;, &quot;download failed&quot;);
  return { format: &quot;srt&quot;, data: response.data };
}
</code></pre>
<h2 id="rules">Rules</h2>
<ol>
<li>Declare both handlers. A declaration without <code>search</code> or without <code>fetch</code> is not valid, and the capability stays off.</li>
<li>A subtitle provider does not need <code>queries</code>. A module that has no query but declares <code>subtitles</code> loads, and the Collection editor does not show it.</li>
<li>The <strong>Enabled</strong> switch of the service in <strong>Settings &gt; Services</strong> decides whether the player asks the provider.</li>
<li>A call has a limit of 30 s.</li>
<li>Do not cache the download link of the site in <code>_mydea.storage</code> or <code>_mydea.cache</code>. Mydea keeps the downloaded file itself.</li>
</ol>
<h2 id="search-handler"><code>search</code> handler</h2>
<p>The handler receives a <code>SubtitleQuery</code> and returns an array of <code>SubtitleCandidate</code>.</p>
<table>
<thead>
<tr>
<th>Field</th>
<th>Type</th>
<th>Meaning</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>mediaType</code></td>
<td><code>&quot;movie&quot;</code> or <code>&quot;tv&quot;</code></td>
<td>For <code>&quot;tv&quot;</code>, the IDs are the IDs of the show, and <code>seasonNumber</code> and <code>episodeNumber</code> identify the episode.</td>
</tr>
<tr>
<td><code>title</code></td>
<td>text or missing</td>
<td>The title of the work. Use it for a text search when no ID is present.</td>
</tr>
<tr>
<td><code>year</code></td>
<td>number or missing</td>
<td>The release year of the work.</td>
</tr>
<tr>
<td><code>tmdbId</code></td>
<td>number or missing</td>
<td>TMDB ID.</td>
</tr>
<tr>
<td><code>imdbId</code></td>
<td>text or missing</td>
<td>IMDb ID with the <code>tt</code> prefix.</td>
</tr>
<tr>
<td><code>seasonNumber</code>, <code>episodeNumber</code></td>
<td>number or missing</td>
<td>Only for <code>&quot;tv&quot;</code>.</td>
</tr>
<tr>
<td><code>languages</code></td>
<td>text array</td>
<td>BCP 47 tags in the order of preference, for example <code>[&quot;zh-Hans&quot;, &quot;en&quot;]</code>. Convert them to the codes of your site.</td>
</tr>
<tr>
<td><code>fileName</code></td>
<td>text or missing</td>
<td>The file name of the video. Sent only when it is a video file name.</td>
</tr>
<tr>
<td><code>fileSize</code></td>
<td>number or missing</td>
<td>The size of a local file in bytes.</td>
</tr>
<tr>
<td><code>fileHash</code></td>
<td>text or missing</td>
<td>The OpenSubtitles hash of a local file: the file size plus the 64-bit little-endian words of the first 64 KiB and of the last 64 KiB, with wrap-around, as 16 lowercase hexadecimal digits. Mydea sends it only for files on this device.</td>
</tr>
</tbody>
</table>
<p>Each <code>SubtitleCandidate</code>:</p>
<table>
<thead>
<tr>
<th>Field</th>
<th>Type</th>
<th>Meaning</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>id</code></td>
<td>text</td>
<td>Required. Mydea sends it back to <code>fetch</code> without a change.</td>
</tr>
<tr>
<td><code>language</code></td>
<td>text</td>
<td>BCP 47 tag of the subtitle.</td>
</tr>
<tr>
<td><code>format</code></td>
<td>text</td>
<td><code>srt</code>, <code>ass</code>, <code>ssa</code>, <code>vtt</code>, or <code>sub</code>.</td>
</tr>
<tr>
<td><code>title</code></td>
<td>text or <code>null</code></td>
<td>The release name. The player shows it below the language.</td>
</tr>
<tr>
<td><code>hearingImpaired</code></td>
<td>boolean or <code>null</code></td>
<td>The subtitle has sounds for the hearing impaired (SDH).</td>
</tr>
<tr>
<td><code>hashMatch</code></td>
<td>boolean or <code>null</code></td>
<td>The site matched <code>fileHash</code>. Mydea shows these rows first.</td>
</tr>
<tr>
<td><code>downloads</code></td>
<td>number or <code>null</code></td>
<td>The download count of the site.</td>
</tr>
<tr>
<td><code>score</code></td>
<td>number or <code>null</code></td>
<td>0 to 1. Orders the rows of your provider.</td>
</tr>
</tbody>
</table>
<p>Mydea sorts the merged rows: hash match first, then the order of <code>languages</code>, then <code>score</code>, then <code>downloads</code>. A provider that fails is left out; the other providers still show their rows.</p>
<h2 id="fetch-handler"><code>fetch</code> handler</h2>
<p>The handler receives <code>{ id }</code> and returns a <code>SubtitleFile</code>.</p>
<table>
<thead>
<tr>
<th>Field</th>
<th>Type</th>
<th>Meaning</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>format</code></td>
<td>text</td>
<td>The format of the file. Missing means the <code>format</code> of the row.</td>
</tr>
<tr>
<td><code>data</code></td>
<td>text</td>
<td>The file content.</td>
</tr>
<tr>
<td><code>base64</code></td>
<td>boolean</td>
<td><code>true</code> when <code>data</code> is Base64, for binary or non-UTF-8 content.</td>
</tr>
</tbody>
</table>
<p>After the download, Mydea:</p>
<ol>
<li>Writes the file into its subtitle cache. The file stays with the item (each episode has its own files) and appears again the next time the user plays the same item. Clearing all caches removes it.</li>
<li>Detects the languages of the text. A Chinese file takes the detected script (Simplified or Traditional), because the tags of subtitle sites are often wrong. A text with two languages becomes a bilingual subtitle.</li>
<li>Shows the service name as the title of the subtitle in the player menu.</li>
</ol>
<h2 id="errors">Errors</h2>
<p>Throw <code>new Error(&quot;text&quot;)</code> for a message that the user must read, such as a reached download limit. Use <code>_mydea.fail(&quot;unauthorized&quot;)</code> for a key or session that the site refuses, and <code>_mydea.fail(&quot;rateLimited&quot;, message, { retryAfterSecs })</code> when the site limits the rate. See <a href="/documents/extension-basics/#rules-for-coding-agents">Extension basics</a>.</p>
1:["$","div",null,{"className":"edition docs-page locale-en","children":[["$","$L6",null,{"current":"documents","children":["$","a",null,{"aria-label":"GitHub","className":"github-link","href":"https://github.com/janlay/mydea-community","rel":"noreferrer","target":"_blank","children":[["$","img",null,{"alt":"","src":"/images/github-mark.png"}],["$","span",null,{"className":"github-link__label","children":"GitHub"}],["$","span",null,{"aria-hidden":"true","children":"↗"}]]}]}],["$","main",null,{"className":"docs-main","children":[["$","aside",null,{"className":"docs-sidebar","aria-label":"Documentation contents","children":[["$","span",null,{"className":"edition-label","children":"CONTENTS"}],[["$","div","Using Mydea",{"className":"docs-group","children":[["$","span",null,{"children":"Using Mydea"}],[["$","a","installation",{"aria-current":"$undefined","href":"/documents/installation/","children":"Install Mydea"}],["$","a","quick-setup",{"aria-current":"$undefined","href":"/documents/quick-setup/","children":"Quick setup"}],["$","a","customizing",{"aria-current":"$undefined","href":"/documents/customizing/","children":"Customizing Mydea"}]]]}],["$","div","Making and sharing",{"className":"docs-group","children":[["$","span",null,{"children":"Making and sharing"}],[["$","a","making-lists",{"aria-current":"$undefined","href":"/documents/making-lists/","children":"Make a List"}],["$","a","sharing-pages",{"aria-current":"$undefined","href":"/documents/sharing-pages/","children":"Share a Page"}],["$","a","submitting-to-community",{"aria-current":"$undefined","href":"/documents/submitting-to-community/","children":"Submit to the Community"}],["$","a","subscribing-to-pages",{"aria-current":"$undefined","href":"/documents/subscribing-to-pages/","children":"Subscribe to a Page"}]]]}],["$","div","Extension development",{"className":"docs-group","children":[["$","span",null,{"children":"Extension development"}],[["$","a","extension-basics",{"aria-current":"$undefined","href":"/documents/extension-basics/","children":"Extension development basics"}],["$","a","queries-guide",{"aria-current":"$undefined","href":"/documents/queries-guide/","children":"Queries"}],["$","a","search",{"aria-current":"$undefined","href":"/documents/search/","children":"Search"}],["$","a","account-login",{"aria-current":"$undefined","href":"/documents/account-login/","children":"Account login"}],["$","a","subtitles",{"aria-current":"page","href":"/documents/subtitles/","children":"Subtitles"}]]]}]]]}],[["$","article",null,{"className":"docs-content","children":[["$","nav",null,{"aria-label":"Breadcrumb","className":"docs-crumbs","children":["$","ol",null,{"children":[["$","li",null,{"children":["$","$L7",null,{"href":"/","children":"Mydea"}]}],["$","li",null,{"children":["$","$L7",null,{"href":"/documents/","children":"Docs"}]}],["$","li",null,{"aria-current":"page","children":"Subtitles"}]]}]}],["$","div",null,{"className":"docs-intro","children":[["$","span",null,{"className":"edition-label","children":"Extension development"}],["$","h1",null,{"children":"Subtitles"}],["$","p",null,{"children":"Declare capabilities.subtitles to add an online subtitle provider to the Mydea player, with the search and fetch handler contracts."}],["$","time",null,{"dateTime":"2026-12-22","children":["Updated ","2026-12-22"]}]]}],["$","nav",null,{"aria-label":"On this page","className":"docs-toc","children":[["$","span",null,{"className":"edition-label","children":"On this page"}],["$","ol",null,{"children":[["$","li","rules",{"className":"$undefined","children":["$","a",null,{"href":"#rules","children":"Rules"}]}],["$","li","search-handler",{"className":"$undefined","children":["$","a",null,{"href":"#search-handler","children":"search handler"}]}],["$","li","fetch-handler",{"className":"$undefined","children":["$","a",null,{"href":"#fetch-handler","children":"fetch handler"}]}],["$","li","errors",{"className":"$undefined","children":["$","a",null,{"href":"#errors","children":"Errors"}]}]]}]]}],["$","div",null,{"className":"docs-body","dangerouslySetInnerHTML":{"__html":"$8"}}]]}],"$L9"]]}],"$La"]}]
b:I["a7a9ba66e508",[],"Mark",1]
9:["$","script",null,{"type":"application/ld+json","dangerouslySetInnerHTML":{"__html":"{\"@context\":\"https://schema.org\",\"@graph\":[{\"@type\":\"TechArticle\",\"headline\":\"Subtitles\",\"description\":\"Declare capabilities.subtitles to add an online subtitle provider to the Mydea player, with the search and fetch handler contracts.\",\"dateModified\":\"2026-12-22\",\"url\":\"https://mydea.janlay.com/documents/subtitles/\",\"mainEntityOfPage\":\"https://mydea.janlay.com/documents/subtitles/\",\"inLanguage\":\"en\",\"publisher\":{\"@type\":\"Organization\",\"name\":\"Mydea\",\"url\":\"https://mydea.janlay.com/\"}},{\"@type\":\"BreadcrumbList\",\"itemListElement\":[{\"@type\":\"ListItem\",\"position\":1,\"name\":\"Mydea\",\"item\":\"https://mydea.janlay.com/\"},{\"@type\":\"ListItem\",\"position\":2,\"name\":\"Mydea Docs\",\"item\":\"https://mydea.janlay.com/documents/\"},{\"@type\":\"ListItem\",\"position\":3,\"name\":\"Subtitles\",\"item\":\"https://mydea.janlay.com/documents/subtitles/\"}]}]}"}}]
a:["$","footer",null,{"className":"site-footer","children":[["$","$L7",null,{"className":"brand","href":"/","children":[["$","$Lb",null,{}],["$","span",null,{"children":"Mydea"}]]}],["$","a",null,{"className":"footer-privacy","href":"/privacy/","children":"Privacy"}],["$","a",null,{"className":"footer-privacy","href":"/terms/","children":"Terms"}],["$","a",null,{"className":"footer-privacy","href":"/support/","children":"Support"}],["$","a",null,{"className":"footer-privacy","href":"/open-source/","children":"Open Source"}],["$","span",null,{"children":"© 2026 MYDEA"}]]}]
