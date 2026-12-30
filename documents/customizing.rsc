2:I["8c0f216c4604",[],"Children",1]
3:I["15c18cfaeeff",[],"LayoutSegmentProvider",1]
4:I["8c0f216c4604",[],"Slot",1]
5:I["593f344dc510",[],"RedirectBoundary",1]
:HL["/assets/index-CTERtbLs.css","style"]
0:{"__route":"route:/documents/customizing/","__interceptionContext":null,"__layoutIds":["layout:/"],"__rootLayout":"/","page:/documents/customizing/":"$L1","layout:/":[[[["$","link","css:/assets/index-CTERtbLs.css",{"rel":"stylesheet","precedence":"vite-rsc/importer-resources","href":"/assets/index-CTERtbLs.css","data-rsc-css-href":"/assets/index-CTERtbLs.css"}],"$undefined"],["$","html",null,{"lang":"en","children":["$","body",null,{"children":["$","$L2",null,{}]}]}]],null],"route:/documents/customizing/":[[["$","meta",null,{"charSet":"utf-8"}],[["$","title","0",{"children":"Customizing Mydea — Mydea Docs"}],["$","meta","1",{"name":"description","content":"Configure Mydea Pages, Collection layouts, grouping, filters, card design slots, title variables, and Appearance themes."}],["$","meta","2",{"name":"keywords","content":"Mydea,personal media workspace,Plex,Emby,Jellyfin,媒体播放器,macOS"}],["$","meta","3",{"property":"og:title","content":"Customizing Mydea — Mydea Docs"}],["$","meta","4",{"property":"og:description","content":"Configure Mydea Pages, Collection layouts, grouping, filters, card design slots, title variables, and Appearance themes."}],["$","meta","5",{"property":"og:url","content":"https://mydea.janlay.com/documents/customizing/"}],["$","meta","6",{"property":"og:type","content":"article"}],["$","meta","7",{"property":"article:modified_time","content":"2026-12-04"}],["$","meta","8",{"name":"twitter:card","content":"summary_large_image"}],["$","meta","9",{"name":"twitter:title","content":"Mydea — Discover, organize, play. All in one place"}],["$","meta","10",{"name":"twitter:description","content":"Build my own media universe"}],["$","meta","11",{"name":"twitter:image","content":"https://mydea.janlay.com/images/og.png"}],["$","link","12",{"rel":"shortcut icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","13",{"rel":"icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","14",{"rel":"canonical","href":"https://mydea.janlay.com/documents/customizing/"}],["$","link","15",{"rel":"alternate","type":"text/markdown","href":"https://mydea.janlay.com/documents/customizing/index.md"}]],[["$","meta","0",{"name":"viewport","content":"width=device-width, initial-scale=1"}],["$","meta","1",{"name":"theme-color","content":"#f2f0e9"}],["$","meta","2",{"name":"color-scheme","content":"light"}]]],["$","$L3",null,{"segmentMap":{"children":["documents","customizing"]},"children":["$","$L4",null,{"id":"layout:/","parallelSlots":"$undefined","children":["$","$L5",null,{"children":["$","$L3",null,{"segmentMap":{"children":[]},"children":["$","$L4",null,{"id":"page:/documents/customizing/"}]}]}]}]}]],"__layoutFlags":{"layout:/":"s"},"__artifactCompatibility":{"schemaVersion":1,"graphVersion":"app-route-graph:aoj8a4jb0vl3","deploymentVersion":"f39cccf8-0a59-4a5a-a8e0-42c1b8dc9893","appElementsSchemaVersion":1,"rscPayloadSchemaVersion":1,"rootBoundaryId":"/","renderEpoch":null}}
6:I["a7a9ba66e508",[],"SiteHeader",1]
7:I["c2747888630f",[],"default",1]
:HL["/images/github-mark.png","image"]
8:T377d,<p>Mydea separates data sources from presentation. A <strong>Page</strong> package (<code>kind: &quot;page&quot;</code>) contains Page-level settings and an ordered <code>collections</code> array. Each <strong>Collection</strong> chooses a service and query (or container items), then sets its title, layout, filters, sorting, paging, grouping, and card design. A <strong>List</strong> document supplies items only; it does not define sorting or card bindings.</p>
<h2 id="page-level-ui">Page-level UI</h2>
<p>Page fields sit at the JSON document root. There is no <code>payload</code> wrapper.</p>
<table>
<thead>
<tr>
<th>Field</th>
<th>Values</th>
<th>Effect</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>title</code></td>
<td>non-empty string</td>
<td>Page title. Required. Cannot start with <code>_</code> or contain <code>/</code>.</td>
</tr>
<tr>
<td><code>icon</code></td>
<td>icon value or <code>null</code></td>
<td>SF Symbol name, emoji, <code>builtin:&lt;name&gt;</code>, <code>http(s)://</code> image or page URL, or <code>gravatar:&lt;email&gt;</code>.</td>
</tr>
<tr>
<td><code>showsCollectionServiceIcons</code></td>
<td>boolean</td>
<td>Show the service icon beside each Collection title. Default <code>false</code>.</td>
</tr>
<tr>
<td><code>contentRatingLimit</code></td>
<td><code>unrestricted</code>, <code>g</code>, <code>pg</code>, <code>pg13</code>, <code>r</code>, <code>nc17</code>, or <code>null</code></td>
<td>Legacy package field. In the app, Content Rating Limit is configured per <strong>Profile</strong> in <strong>Settings &gt; General</strong>.</td>
</tr>
<tr>
<td><code>shortsVisibility</code></td>
<td>object</td>
<td>Set <code>showsShorts</code>, <code>showsMusicShorts</code>, and <code>showsAdvertShorts</code> independently.</td>
</tr>
<tr>
<td><code>originRegionFilter</code></td>
<td>object</td>
<td>Set <code>hiddenRegion</code> to an ISO 3166-1 alpha-2 region code (for example <code>&quot;IN&quot;</code>). Empty string hides no region. Requires TMDB connected and enabled.</td>
</tr>
<tr>
<td><code>pageFilters</code></td>
<td>filter array</td>
<td>Conditions on shared Catalog fields (<code>title</code>, <code>originalTitle</code>, <code>genre</code>, <code>releaseDate</code>, <code>rating</code>, <code>runtime</code>, <code>streamingReleaseDate</code>) applied across Collections. <code>Libraries</code>, <code>Continue Watching</code>, and raw video items ignore Page filters.</td>
</tr>
<tr>
<td><code>collections</code></td>
<td>array</td>
<td>Ordered Collection definitions. Required.</td>
</tr>
</tbody>
</table>
<p>Example:</p>
<pre><code class="language-json">{
  &quot;schemaVersion&quot;: 2,
  &quot;kind&quot;: &quot;page&quot;,
  &quot;title&quot;: &quot;Festival Desk&quot;,
  &quot;icon&quot;: &quot;film&quot;,
  &quot;showsCollectionServiceIcons&quot;: true,
  &quot;shortsVisibility&quot;: {
    &quot;showsShorts&quot;: false,
    &quot;showsMusicShorts&quot;: true,
    &quot;showsAdvertShorts&quot;: false
  },
  &quot;originRegionFilter&quot;: { &quot;hiddenRegion&quot;: &quot;US&quot; },
  &quot;collections&quot;: []
}
</code></pre>
<p>Use <code>schemaVersion</code> <code>1</code> or <code>2</code> for a Page package. Version <code>2</code> writes only card-design changes from the service default; version <code>1</code> writes the full design list. Exports omit fields that equal their defaults and never embed Shares or credentials (<code>Shares</code> sources export as <code>*</code>).</p>
<h2 id="collection-layouts">Collection layouts</h2>
<p>Every Query Collection requires <code>title</code>, <code>layout</code>, <code>service</code>, and <code>query</code> unless the selected service has a fixed layout. Supported <code>layout</code> values are:</p>
<table>
<thead>
<tr>
<th>JSON <code>layout</code></th>
<th>Display name</th>
<th>Notes</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>carousel</code> / <code>hero</code></td>
<td><code>Carousel</code></td>
<td>Immersive full-width backdrop carousel. Allowed only as the first Collection on a Page; moving it down converts it to <code>Grid - Backdrop</code>.</td>
</tr>
<tr>
<td><code>grid</code></td>
<td><code>Grid - Poster</code></td>
<td>Horizontal scrolling poster cards. Default for non-first Collections.</td>
</tr>
<tr>
<td><code>backdrop</code></td>
<td><code>Grid - Backdrop</code></td>
<td>Horizontal scrolling backdrop cards with title, rating, and genres.</td>
</tr>
<tr>
<td><code>itunes</code></td>
<td><code>iTunes - Cover Flow</code></td>
<td>Experimental 3D cover flow with reflections. Does not support Design Mode.</td>
</tr>
<tr>
<td><code>hive</code></td>
<td><code>Hive</code></td>
<td>Staggered hexagonal poster grid filling the window width. Adjacent Hive Collections merge seamlessly. Does not support Design Mode.</td>
</tr>
<tr>
<td><code>film</code></td>
<td><code>Film Strip</code></td>
<td>Horizontal scrolling 35mm film frames using backdrops. Does not support Design Mode.</td>
</tr>
<tr>
<td><code>list</code></td>
<td><code>List</code></td>
<td>Compact list layout (available for Container Collections).</td>
</tr>
<tr>
<td><code>library</code></td>
<td><code>Library</code></td>
<td>Automatic hidden layout used only by <code>media.library</code> (<code>Shares</code>) <code>Libraries</code> queries.</td>
</tr>
</tbody>
</table>
<p>YouTube Collections, <code>Continue Watching</code> (<code>service: &quot;media.library&quot;</code>, <code>query: &quot;continue_watching&quot;</code>), and the profile <code>Queue</code> (<code>service: &quot;mydea&quot;</code>, <code>query: &quot;queue&quot;</code>) have fixed layouts and ignore custom layout choices.</p>
<pre><code class="language-json">{
  &quot;title&quot;: &quot;Cannes Winners&quot;,
  &quot;layout&quot;: &quot;grid&quot;,
  &quot;service&quot;: &quot;mydea&quot;,
  &quot;query&quot;: &quot;list&quot;,
  &quot;params&quot;: [
    { &quot;name&quot;: &quot;url&quot;, &quot;value&quot;: &quot;https://example.com/cannes.list.json&quot; }
  ],
  &quot;sortBy&quot;: [[&quot;awardYear&quot;, &quot;desc&quot;]],
  &quot;limit&quot;: 20
}
</code></pre>
<p>For a Mydea List Collection, <code>sortBy</code> field names match the List item keys. <code>limit</code> caps the displayed count after filters run. <code>queryPageSize</code> sets the page size, and <code>cacheTtlInDays</code> sets the Collection cache duration. <code>filters</code> and <code>filterMatchMode</code> (<code>all</code> or <code>any</code>) constrain matching items.</p>
<h3 id="grouped-list-results">Grouped List results</h3>
<p>Mydea List Collections can bucket results by a numeric item field using <code>grouping</code>:</p>
<ul>
<li><code>field</code>: numeric property key on each item.</li>
<li><code>buckets</code>: comma-separated segment starts in strictly increasing or decreasing order. The written order controls the display order. Use <code>,,</code> to auto-fill evenly spaced steps from the two preceding values (for example, <code>1950,1960,,2020</code>). Items with missing or non-numeric values join no group.</li>
<li><code>label</code>: group title template using <code>{start}</code> and <code>{end}</code> (<code>{end}</code> is empty for the largest segment). Defaults to <code>{start}+</code>. When the Collection's own <code>title</code> is empty, group titles render with primary Collection heading styling.</li>
<li><code>limit</code> becomes the maximum number of items per group.</li>
</ul>
<pre><code class="language-json">&quot;grouping&quot;: {
  &quot;field&quot;: &quot;awardYear&quot;,
  &quot;buckets&quot;: &quot;2024,2020,2010&quot;,
  &quot;label&quot;: &quot;{start}–{end}&quot;
}
</code></pre>
<h2 id="collection-titles-and-variables">Collection titles and variables</h2>
<p><code>title</code> is the visible Collection heading. For a <code>mydea</code> List, the List document's top-level <code>title</code> fills an empty Collection title when loaded, while the Page's Collection <code>title</code> remains the presentation title.</p>
<p>Collection titles support runtime placeholders without mutating the stored template:</p>
<ul>
<li><code>$service.title</code>, <code>$service.icon</code>, <code>$query.title</code>, <code>$query.icon</code></li>
<li><code>$&lt;param&gt;.title</code>, <code>$&lt;param&gt;.icon</code>, <code>$&lt;param&gt;.value</code></li>
<li><code>$&lt;param&gt;.selectedItem.title</code>, <code>$&lt;param&gt;.selectedItem.icon</code>, <code>$&lt;param&gt;.selectedItem.value</code> (for <code>enumeration</code> and <code>multi_select</code> parameters)</li>
<li><code>$&lt;param&gt;.shortcut.*</code> and the shorthand <code>$$&lt;param&gt;</code> for <code>$&lt;param&gt;.shortcut.selectedItem.title</code></li>
<li>Query-declared variables (such as <code>$_playlist</code> or <code>$channel.title</code>)</li>
<li>Fallbacks: <code>${path:default}</code>, <code>${path:-default}</code>, and <code>${path:+alt}</code></li>
</ul>
<p>In the Collection editor, click the <strong>Insert Variable (<code>{}</code>)</strong> button next to the title field or drag any supported control directly into the title box.</p>
<h2 id="card-text-and-design">Card text and design</h2>
<p>Use <code>bindings</code> as a publisher shorthand for the first three text rows below the artwork. Each entry can be <code>&quot;Title with Year&quot;</code>, <code>&quot;Rating&quot;</code> (case-insensitive), or a custom item field key. Mydea applies <code>bindings</code> on import and subscription when <code>designItems</code> is omitted or empty; exports never write <code>bindings</code>.</p>
<pre><code class="language-json">&quot;bindings&quot;: [&quot;Title with Year&quot;, &quot;tagline&quot;, &quot;awardYear&quot;]
</code></pre>
<p>For exact slot placement in a Page package, use <code>designItems</code>. Slots <code>1</code> to <code>4</code> are the four artwork corners (<code>1</code> bottom-left, <code>2</code> top-left, <code>3</code> top-right, <code>4</code> bottom-right), and slots <code>5</code> to <code>7</code> are the three detail rows below the artwork (<code>5</code> first row, <code>6</code> second row, <code>7</code> third row).</p>
<table>
<thead>
<tr>
<th><code>kind</code></th>
<th>Allowed slots</th>
<th>Meaning</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>rating</code>, <code>watched</code>, <code>playable</code>, <code>quality</code>, <code>resumeRest</code></td>
<td>Corners (<code>1</code>–<code>4</code>) or rows (<code>5</code>–<code>7</code>)</td>
<td>Built-in short fields. <code>quality</code> shows <code>Playable</code> with resolution (<code>8K</code>, <code>4K</code>, <code>1080P</code>, <code>720P</code>, <code>540P</code>). <code>resumeRest</code> applies to <code>Continue Watching</code> and YouTube.</td>
</tr>
<tr>
<td><code>titleWithYear</code>, <code>showWithDate</code>, <code>episodeLine</code>, <code>sources</code></td>
<td>Rows (<code>5</code>–<code>7</code>)</td>
<td>Built-in text lines. <code>showWithDate</code> and <code>episodeLine</code> apply to episodes and <code>Continue Watching</code>. <code>sources</code> applies to <code>Library</code> Collections.</td>
</tr>
<tr>
<td><code>field</code></td>
<td>Rows (<code>5</code>–<code>7</code>)</td>
<td>Custom item or service field named by <code>fieldKey</code>.</td>
</tr>
<tr>
<td><code>empty</code></td>
<td>Any (<code>1</code>–<code>7</code>)</td>
<td>Clears the default binding at that <code>row</code>.</td>
</tr>
</tbody>
</table>
<pre><code class="language-json">&quot;designItems&quot;: [
  { &quot;row&quot;: 5, &quot;kind&quot;: &quot;titleWithYear&quot;, &quot;title&quot;: &quot;Title with Year&quot; },
  { &quot;row&quot;: 6, &quot;kind&quot;: &quot;field&quot;, &quot;fieldKey&quot;: &quot;tagline&quot;, &quot;title&quot;: &quot;Note&quot; },
  { &quot;row&quot;: 7, &quot;kind&quot;: &quot;field&quot;, &quot;fieldKey&quot;: &quot;awardYear&quot;, &quot;title&quot;: &quot;Award year&quot; }
]
</code></pre>
<p>In schema version <code>2</code>, omit unchanged rows to keep the service default (<code>Rating</code> at bottom-left, <code>Playable</code> at top-left except <code>Library</code> services, <code>Watched</code> at top-right, <code>Title with Year</code> at row 1, and <code>Tagline</code> at row 2 on standard grids). Blank rows collapse automatically during browsing so empty lines take no vertical space.</p>
<h2 id="appearance-and-themes">Appearance and Themes</h2>
<p>Open <strong>Settings &gt; Appearance</strong> to customize global colors and Collection typography, or import and export <strong>Theme</strong> files (<code>schemaVersion: 1</code>, <code>kind: &quot;theme&quot;</code>, <code>title</code>, plus optional <code>global</code>, <code>page</code>, and <code>collection</code> objects):</p>
<ul>
<li><strong>Global</strong>: <strong>Tint Color</strong> (default <code>#03788E</code>) and Theme JSON import/export (shared across all Profiles).</li>
<li><strong>Page</strong>: Single <strong>Page Background Color</strong> (default <code>#0E1116</code>) with automatic text contrast and <strong>Transition Range</strong> (<code>10%</code>–<code>100%</code>, default <code>40%</code>) for Carousel bottom fades.</li>
<li><strong>Collection</strong>: Title icon visibility (<code>Always</code> or <code>On Hover</code>), icon and title colors, title font and size, vertical and horizontal spacing, <strong>Card Size</strong> (<code>60%</code>–<code>140%</code>), and <strong>Text Size</strong> (<code>80%</code>–<code>130%</code>).</li>
</ul>
<h2 id="agent-checklist">Agent checklist</h2>
<ol>
<li>Put Page settings and ordered <code>collections</code> at the root of a <code>kind: &quot;page&quot;</code> document.</li>
<li>Keep List documents focused on metadata and items; put layout, sorting, filters, grouping, and card bindings on the referencing Collection.</li>
<li>Use <code>row</code> (<code>1</code>–<code>4</code> for corners, <code>5</code>–<code>7</code> for detail rows) and <code>kind</code> inside <code>designItems</code>.</li>
<li>For List data, sort by actual item keys and bind custom properties with <code>kind: &quot;field&quot;</code> and <code>fieldKey</code>.</li>
<li>Never include Shares or credentials in a Page or Theme package.</li>
</ol>
1:["$","div",null,{"className":"edition docs-page locale-en","children":[["$","$L6",null,{"current":"documents","children":["$","a",null,{"aria-label":"GitHub","className":"github-link","href":"https://github.com/janlay/mydea-community","rel":"noreferrer","target":"_blank","children":[["$","img",null,{"alt":"","src":"/images/github-mark.png"}],["$","span",null,{"className":"github-link__label","children":"GitHub"}],["$","span",null,{"aria-hidden":"true","children":"↗"}]]}]}],["$","main",null,{"className":"docs-main","children":[["$","aside",null,{"className":"docs-sidebar","aria-label":"Documentation contents","children":[["$","span",null,{"className":"edition-label","children":"CONTENTS"}],[["$","div","Using Mydea",{"className":"docs-group","children":[["$","span",null,{"children":"Using Mydea"}],[["$","a","installation",{"aria-current":"$undefined","href":"/documents/installation/","children":"Install Mydea"}],["$","a","quick-setup",{"aria-current":"$undefined","href":"/documents/quick-setup/","children":"Quick setup"}],["$","a","customizing",{"aria-current":"page","href":"/documents/customizing/","children":"Customizing Mydea"}]]]}],["$","div","Making and sharing",{"className":"docs-group","children":[["$","span",null,{"children":"Making and sharing"}],[["$","a","making-lists",{"aria-current":"$undefined","href":"/documents/making-lists/","children":"Make a List"}],["$","a","sharing-pages",{"aria-current":"$undefined","href":"/documents/sharing-pages/","children":"Share a Page"}],["$","a","submitting-to-community",{"aria-current":"$undefined","href":"/documents/submitting-to-community/","children":"Submit to the Community"}],["$","a","subscribing-to-pages",{"aria-current":"$undefined","href":"/documents/subscribing-to-pages/","children":"Subscribe to a Page"}]]]}],["$","div","Extension development",{"className":"docs-group","children":[["$","span",null,{"children":"Extension development"}],[["$","a","extension-basics",{"aria-current":"$undefined","href":"/documents/extension-basics/","children":"Extension development basics"}],["$","a","queries-guide",{"aria-current":"$undefined","href":"/documents/queries-guide/","children":"Queries"}],["$","a","search",{"aria-current":"$undefined","href":"/documents/search/","children":"Search"}],["$","a","account-login",{"aria-current":"$undefined","href":"/documents/account-login/","children":"Account login"}],["$","a","subtitles",{"aria-current":"$undefined","href":"/documents/subtitles/","children":"Subtitles"}]]]}]]]}],[["$","article",null,{"className":"docs-content","children":[["$","nav",null,{"aria-label":"Breadcrumb","className":"docs-crumbs","children":["$","ol",null,{"children":[["$","li",null,{"children":["$","$L7",null,{"href":"/","children":"Mydea"}]}],["$","li",null,{"children":["$","$L7",null,{"href":"/documents/","children":"Docs"}]}],["$","li",null,{"aria-current":"page","children":"Customizing Mydea"}]]}]}],["$","div",null,{"className":"docs-intro","children":[["$","span",null,{"className":"edition-label","children":"Using Mydea"}],["$","h1",null,{"children":"Customizing Mydea"}],["$","p",null,{"children":"Configure Mydea Pages, Collection layouts, grouping, filters, card design slots, title variables, and Appearance themes."}],["$","time",null,{"dateTime":"2026-12-04","children":["Updated ","2026-12-04"]}]]}],["$","nav",null,{"aria-label":"On this page","className":"docs-toc","children":[["$","span",null,{"className":"edition-label","children":"On this page"}],["$","ol",null,{"children":[["$","li","page-level-ui",{"className":"$undefined","children":["$","a",null,{"href":"#page-level-ui","children":"Page-level UI"}]}],["$","li","collection-layouts",{"className":"$undefined","children":["$","a",null,{"href":"#collection-layouts","children":"Collection layouts"}]}],["$","li","grouped-list-results",{"className":"is-sub","children":["$","a",null,{"href":"#grouped-list-results","children":"Grouped List results"}]}],["$","li","collection-titles-and-variables",{"className":"$undefined","children":["$","a",null,{"href":"#collection-titles-and-variables","children":"Collection titles and variables"}]}],["$","li","card-text-and-design",{"className":"$undefined","children":["$","a",null,{"href":"#card-text-and-design","children":"Card text and design"}]}],["$","li","appearance-and-themes",{"className":"$undefined","children":["$","a",null,{"href":"#appearance-and-themes","children":"Appearance and Themes"}]}],["$","li","agent-checklist",{"className":"$undefined","children":["$","a",null,{"href":"#agent-checklist","children":"Agent checklist"}]}]]}]]}],["$","div",null,{"className":"docs-body","dangerouslySetInnerHTML":{"__html":"$8"}}]]}],"$L9"]]}],"$La"]}]
b:I["a7a9ba66e508",[],"Mark",1]
9:["$","script",null,{"type":"application/ld+json","dangerouslySetInnerHTML":{"__html":"{\"@context\":\"https://schema.org\",\"@graph\":[{\"@type\":\"TechArticle\",\"headline\":\"Customizing Mydea\",\"description\":\"Configure Mydea Pages, Collection layouts, grouping, filters, card design slots, title variables, and Appearance themes.\",\"dateModified\":\"2026-12-04\",\"url\":\"https://mydea.janlay.com/documents/customizing/\",\"mainEntityOfPage\":\"https://mydea.janlay.com/documents/customizing/\",\"inLanguage\":\"en\",\"publisher\":{\"@type\":\"Organization\",\"name\":\"Mydea\",\"url\":\"https://mydea.janlay.com/\"}},{\"@type\":\"BreadcrumbList\",\"itemListElement\":[{\"@type\":\"ListItem\",\"position\":1,\"name\":\"Mydea\",\"item\":\"https://mydea.janlay.com/\"},{\"@type\":\"ListItem\",\"position\":2,\"name\":\"Mydea Docs\",\"item\":\"https://mydea.janlay.com/documents/\"},{\"@type\":\"ListItem\",\"position\":3,\"name\":\"Customizing Mydea\",\"item\":\"https://mydea.janlay.com/documents/customizing/\"}]}]}"}}]
a:["$","footer",null,{"className":"site-footer","children":[["$","$L7",null,{"className":"brand","href":"/","children":[["$","$Lb",null,{}],["$","span",null,{"children":"Mydea"}]]}],["$","a",null,{"className":"footer-privacy","href":"/privacy/","children":"Privacy"}],["$","a",null,{"className":"footer-privacy","href":"/terms/","children":"Terms"}],["$","a",null,{"className":"footer-privacy","href":"/support/","children":"Support"}],["$","a",null,{"className":"footer-privacy","href":"/open-source/","children":"Open Source"}],["$","span",null,{"children":"© 2026 MYDEA"}]]}]
