2:I["8c0f216c4604",[],"Children",1]
3:I["15c18cfaeeff",[],"LayoutSegmentProvider",1]
4:I["8c0f216c4604",[],"Slot",1]
5:I["593f344dc510",[],"RedirectBoundary",1]
:HL["/assets/index-CTERtbLs.css","style"]
0:{"__route":"route:/documents/installation/","__interceptionContext":null,"__layoutIds":["layout:/"],"__rootLayout":"/","page:/documents/installation/":"$L1","layout:/":[[[["$","link","css:/assets/index-CTERtbLs.css",{"rel":"stylesheet","precedence":"vite-rsc/importer-resources","href":"/assets/index-CTERtbLs.css","data-rsc-css-href":"/assets/index-CTERtbLs.css"}],"$undefined"],["$","html",null,{"lang":"en","children":["$","body",null,{"children":["$","$L2",null,{}]}]}]],null],"route:/documents/installation/":[[["$","meta",null,{"charSet":"utf-8"}],[["$","title","0",{"children":"Install Mydea — Mydea Docs"}],["$","meta","1",{"name":"description","content":"Check supported Apple platforms, install the macOS TestFlight beta, and use mydea:// deep links, widgets, Siri, and Shortcuts."}],["$","meta","2",{"name":"keywords","content":"Mydea,personal media workspace,Plex,Emby,Jellyfin,媒体播放器,macOS"}],["$","meta","3",{"property":"og:title","content":"Install Mydea — Mydea Docs"}],["$","meta","4",{"property":"og:description","content":"Check supported Apple platforms, install the macOS TestFlight beta, and use mydea:// deep links, widgets, Siri, and Shortcuts."}],["$","meta","5",{"property":"og:url","content":"https://mydea.janlay.com/documents/installation/"}],["$","meta","6",{"property":"og:type","content":"article"}],["$","meta","7",{"property":"article:modified_time","content":"2026-12-04"}],["$","meta","8",{"name":"twitter:card","content":"summary_large_image"}],["$","meta","9",{"name":"twitter:title","content":"Mydea — Discover, organize, play. All in one place"}],["$","meta","10",{"name":"twitter:description","content":"Build my own media universe"}],["$","meta","11",{"name":"twitter:image","content":"https://mydea.janlay.com/images/og.png"}],["$","link","12",{"rel":"shortcut icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","13",{"rel":"icon","href":"https://mydea.janlay.com/images/favicon.png"}],["$","link","14",{"rel":"canonical","href":"https://mydea.janlay.com/documents/installation/"}],["$","link","15",{"rel":"alternate","type":"text/markdown","href":"https://mydea.janlay.com/documents/installation/index.md"}]],[["$","meta","0",{"name":"viewport","content":"width=device-width, initial-scale=1"}],["$","meta","1",{"name":"theme-color","content":"#f2f0e9"}],["$","meta","2",{"name":"color-scheme","content":"light"}]]],["$","$L3",null,{"segmentMap":{"children":["documents","installation"]},"children":["$","$L4",null,{"id":"layout:/","parallelSlots":"$undefined","children":["$","$L5",null,{"children":["$","$L3",null,{"segmentMap":{"children":[]},"children":["$","$L4",null,{"id":"page:/documents/installation/"}]}]}]}]}]],"__layoutFlags":{"layout:/":"s"},"__artifactCompatibility":{"schemaVersion":1,"graphVersion":"app-route-graph:aoj8a4jb0vl3","deploymentVersion":"f39cccf8-0a59-4a5a-a8e0-42c1b8dc9893","appElementsSchemaVersion":1,"rscPayloadSchemaVersion":1,"rootBoundaryId":"/","renderEpoch":null}}
6:I["a7a9ba66e508",[],"SiteHeader",1]
7:I["c2747888630f",[],"default",1]
:HL["/images/github-mark.png","image"]
8:T16e3,<p>Mydea is an Apple multi-platform application powered by a shared core. The public beta currently targets macOS through TestFlight.</p>
<h2 id="platforms-and-requirements">Platforms and requirements</h2>
<table>
<thead>
<tr>
<th>Platform</th>
<th>Minimum OS</th>
<th>Status</th>
<th>Notes</th>
</tr>
</thead>
<tbody>
<tr>
<td>macOS</td>
<td>macOS 15.0 (Apple Silicon)</td>
<td>Public beta</td>
<td>Full Page and Collection designer, Share configuration, windowed player, keyboard shortcuts, and advanced playback settings.</td>
</tr>
<tr>
<td>iOS and iPadOS</td>
<td>iOS / iPadOS 18.0</td>
<td>In development</td>
<td>Browsing, search, media detail, playback, Continue Watching, and touch-adapted Page and Collection editing. Uses the same bundle ID (<code>com.janlay.mydea</code>).</td>
</tr>
<tr>
<td>tvOS</td>
<td>tvOS 18.0</td>
<td>Planned</td>
<td>Focus-driven lean-back browsing and playback without complex form editing or embedded web views.</td>
</tr>
<tr>
<td>Android</td>
<td>Android 8.0 (API 26)</td>
<td>Planned</td>
<td>Phone, tablet, and Android TV support.</td>
</tr>
</tbody>
</table>
<p>Install the macOS beta from the <a href="https://testflight.apple.com/join/wGcps6Tw">Mydea TestFlight invitation</a>. The app runs in the macOS App Sandbox with no built-in telemetry or user account system.</p>
<h2 id="url-scheme-mydea">URL Scheme (<code>mydea://</code>)</h2>
<p>Mydea registers the <code>mydea://</code> URL scheme. Other apps and scripts can open a Page, a media item, a lookup, a player action, or a Community import link. Encode spaces and reserved characters in path segments.</p>
<table>
<thead>
<tr>
<th>Link</th>
<th>Action and parameters</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>mydea:///</code> or <code>mydea:///page</code></td>
<td>Open the first Page.</td>
</tr>
<tr>
<td><code>mydea:///page/&lt;page_name&gt;</code></td>
<td>Open the named Page. <code>_default</code> means the first Page. Page names are case-insensitive.</td>
</tr>
<tr>
<td><code>mydea:///page/&lt;page_name&gt;/settings</code></td>
<td>Open Page settings for that Page.</td>
</tr>
<tr>
<td><code>mydea:///page/&lt;page_name&gt;/collection/new</code></td>
<td>Create a Collection on the target Page. Optional query keys: <code>title</code>, <code>service</code>, <code>query</code>, <code>type</code> (<code>query</code> or <code>container</code>), <code>layout</code>, <code>limit</code>, <code>pageSize</code>, <code>cache</code>, and <code>p.&lt;name&gt;</code> for query parameters.</td>
</tr>
<tr>
<td><code>mydea:///movie/&lt;id&gt;</code> or <code>mydea:///tv/&lt;id&gt;</code></td>
<td>Open a movie or TV show. TV links can add <code>/s/&lt;season&gt;</code> and <code>/e/&lt;episode&gt;</code>. <code>/show</code> is optional. Use a Catalog ID or <code>&lt;provider&gt;/&lt;external_id&gt;</code> (for example, <code>/movie/imdb/tt0033467</code>).</td>
</tr>
<tr>
<td><code>mydea:///movie/&lt;id&gt;/play</code> or <code>mydea:///tv/&lt;id&gt;/play</code></td>
<td>Open the item and start playback in parallel. TV links can include season and episode segments. Add <code>?audioMode=1</code> to start in audio mode.</td>
</tr>
<tr>
<td><code>mydea:///lookup?&lt;provider&gt;=&lt;id&gt;</code></td>
<td>Find a local Catalog item by its first non-empty external ID parameter. Supported keys: <code>tmdb</code>, <code>imdb</code>, <code>tvdb</code>, <code>trakt</code>, <code>douban</code>, <code>letterboxd</code>, <code>rottentomatoes</code>.</td>
</tr>
<tr>
<td><code>mydea:///player/seek?position=&lt;seconds&gt;</code></td>
<td>Seek in the active player. Unsigned numbers are absolute seconds. Prefixed <code>+</code> or <code>-</code> values are relative offsets.</td>
</tr>
<tr>
<td><code>mydea:///play/last</code></td>
<td>Replay the last built-in player item or YouTube video from its resume position.</td>
</tr>
<tr>
<td><code>mydea:///import/page/&lt;category&gt;/&lt;collection&gt;/&lt;language&gt;/&lt;path&gt;</code></td>
<td>Import a Community Page package. Add <code>?collectionIndex=0,2</code> (0-based) to import selected Collections as unsubscribed copies.</td>
</tr>
<tr>
<td><code>mydea:///import/theme/&lt;path&gt;</code></td>
<td>Import a Community Theme file.</td>
</tr>
</tbody>
</table>
<p>Mydea creates Catalog entries lazily when you browse, identify, or sync a title. A <code>/lookup</code> or external ID link matches items that already exist in your local Catalog.</p>
<p>When a <code>/play</code> deep link launches Mydea while the main window is closed, Mydea opens in standalone player mode and exits when the player closes. Press <code>⌘,</code> or click the Dock icon to open the main window and return to normal mode. Links that fail to parse or resolve write an <code>ERROR</code> log entry (and show a local notification) without changing the current screen.</p>
<h2 id="widgets-siri-and-shortcuts">Widgets, Siri, and Shortcuts</h2>
<ul>
<li><strong>Widgets</strong>: Small and medium <strong>Watching</strong> widgets are available on macOS and iOS. They display the active profile's playback queue and Continue Watching poster, with a direct play/pause button.</li>
<li><strong>Siri and Shortcuts</strong>: Siri supports &quot;Play Mydea&quot; to resume the active player or start the profile queue. Shortcuts includes actions to play, pause, stop, and check whether playback is active.</li>
<li><strong>Player shortcuts (macOS)</strong>: Press <code>Space</code> to play or pause, arrow keys to seek, <code>M</code> to mute, <code>[</code> and <code>]</code> to adjust speed, <code>F</code> or <code>Enter</code> for full screen, <code>⇧←</code> and <code>⇧→</code> to jump to the previous or next subtitle cue, <code>⌘O</code> to open a local file, and <code>⌘,</code> to open Settings.</li>
</ul>
<p>After installation, continue to <a href="/documents/quick-setup/">Quick setup</a>.</p>
1:["$","div",null,{"className":"edition docs-page locale-en","children":[["$","$L6",null,{"current":"documents","children":["$","a",null,{"aria-label":"GitHub","className":"github-link","href":"https://github.com/janlay/mydea-community","rel":"noreferrer","target":"_blank","children":[["$","img",null,{"alt":"","src":"/images/github-mark.png"}],["$","span",null,{"className":"github-link__label","children":"GitHub"}],["$","span",null,{"aria-hidden":"true","children":"↗"}]]}]}],["$","main",null,{"className":"docs-main","children":[["$","aside",null,{"className":"docs-sidebar","aria-label":"Documentation contents","children":[["$","span",null,{"className":"edition-label","children":"CONTENTS"}],[["$","div","Using Mydea",{"className":"docs-group","children":[["$","span",null,{"children":"Using Mydea"}],[["$","a","installation",{"aria-current":"page","href":"/documents/installation/","children":"Install Mydea"}],["$","a","quick-setup",{"aria-current":"$undefined","href":"/documents/quick-setup/","children":"Quick setup"}],["$","a","customizing",{"aria-current":"$undefined","href":"/documents/customizing/","children":"Customizing Mydea"}]]]}],["$","div","Making and sharing",{"className":"docs-group","children":[["$","span",null,{"children":"Making and sharing"}],[["$","a","making-lists",{"aria-current":"$undefined","href":"/documents/making-lists/","children":"Make a List"}],["$","a","sharing-pages",{"aria-current":"$undefined","href":"/documents/sharing-pages/","children":"Share a Page"}],["$","a","submitting-to-community",{"aria-current":"$undefined","href":"/documents/submitting-to-community/","children":"Submit to the Community"}],["$","a","subscribing-to-pages",{"aria-current":"$undefined","href":"/documents/subscribing-to-pages/","children":"Subscribe to a Page"}]]]}],["$","div","Extension development",{"className":"docs-group","children":[["$","span",null,{"children":"Extension development"}],[["$","a","extension-basics",{"aria-current":"$undefined","href":"/documents/extension-basics/","children":"Extension development basics"}],["$","a","queries-guide",{"aria-current":"$undefined","href":"/documents/queries-guide/","children":"Queries"}],["$","a","search",{"aria-current":"$undefined","href":"/documents/search/","children":"Search"}],["$","a","account-login",{"aria-current":"$undefined","href":"/documents/account-login/","children":"Account login"}],["$","a","subtitles",{"aria-current":"$undefined","href":"/documents/subtitles/","children":"Subtitles"}]]]}]]]}],[["$","article",null,{"className":"docs-content","children":[["$","nav",null,{"aria-label":"Breadcrumb","className":"docs-crumbs","children":["$","ol",null,{"children":[["$","li",null,{"children":["$","$L7",null,{"href":"/","children":"Mydea"}]}],["$","li",null,{"children":["$","$L7",null,{"href":"/documents/","children":"Docs"}]}],["$","li",null,{"aria-current":"page","children":"Install Mydea"}]]}]}],["$","div",null,{"className":"docs-intro","children":[["$","span",null,{"className":"edition-label","children":"Using Mydea"}],["$","h1",null,{"children":"Install Mydea"}],["$","p",null,{"children":"Check supported Apple platforms, install the macOS TestFlight beta, and use mydea:// deep links, widgets, Siri, and Shortcuts."}],["$","time",null,{"dateTime":"2026-12-04","children":["Updated ","2026-12-04"]}]]}],["$","nav",null,{"aria-label":"On this page","className":"docs-toc","children":[["$","span",null,{"className":"edition-label","children":"On this page"}],["$","ol",null,{"children":[["$","li","platforms-and-requirements",{"className":"$undefined","children":["$","a",null,{"href":"#platforms-and-requirements","children":"Platforms and requirements"}]}],["$","li","url-scheme-mydea",{"className":"$undefined","children":["$","a",null,{"href":"#url-scheme-mydea","children":"URL Scheme (mydea://)"}]}],["$","li","widgets-siri-and-shortcuts",{"className":"$undefined","children":["$","a",null,{"href":"#widgets-siri-and-shortcuts","children":"Widgets, Siri, and Shortcuts"}]}]]}]]}],["$","div",null,{"className":"docs-body","dangerouslySetInnerHTML":{"__html":"$8"}}]]}],"$L9"]]}],"$La"]}]
b:I["a7a9ba66e508",[],"Mark",1]
9:["$","script",null,{"type":"application/ld+json","dangerouslySetInnerHTML":{"__html":"{\"@context\":\"https://schema.org\",\"@graph\":[{\"@type\":\"TechArticle\",\"headline\":\"Install Mydea\",\"description\":\"Check supported Apple platforms, install the macOS TestFlight beta, and use mydea:// deep links, widgets, Siri, and Shortcuts.\",\"dateModified\":\"2026-12-04\",\"url\":\"https://mydea.janlay.com/documents/installation/\",\"mainEntityOfPage\":\"https://mydea.janlay.com/documents/installation/\",\"inLanguage\":\"en\",\"publisher\":{\"@type\":\"Organization\",\"name\":\"Mydea\",\"url\":\"https://mydea.janlay.com/\"}},{\"@type\":\"BreadcrumbList\",\"itemListElement\":[{\"@type\":\"ListItem\",\"position\":1,\"name\":\"Mydea\",\"item\":\"https://mydea.janlay.com/\"},{\"@type\":\"ListItem\",\"position\":2,\"name\":\"Mydea Docs\",\"item\":\"https://mydea.janlay.com/documents/\"},{\"@type\":\"ListItem\",\"position\":3,\"name\":\"Install Mydea\",\"item\":\"https://mydea.janlay.com/documents/installation/\"}]}]}"}}]
a:["$","footer",null,{"className":"site-footer","children":[["$","$L7",null,{"className":"brand","href":"/","children":[["$","$Lb",null,{}],["$","span",null,{"children":"Mydea"}]]}],["$","a",null,{"className":"footer-privacy","href":"/privacy/","children":"Privacy"}],["$","a",null,{"className":"footer-privacy","href":"/terms/","children":"Terms"}],["$","a",null,{"className":"footer-privacy","href":"/support/","children":"Support"}],["$","a",null,{"className":"footer-privacy","href":"/open-source/","children":"Open Source"}],["$","span",null,{"children":"© 2026 MYDEA"}]]}]
