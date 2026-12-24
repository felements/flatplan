/// Multistatus answers captured from real servers on 2026-12-24, for a
/// folder `Мой budget` holding `a b é.yaml`, the marker and a subfolder.
library;

/// `httpd:2.4.72` with `mod_dav_fs`, PROPFIND `Depth: 1` of
/// `/dav/Мой budget/`. Properties use the prefix `lp1`; the folder's
/// `getcontentlength` comes back in a 404 propstat.
const apacheListing = r'''<?xml version="1.0" encoding="utf-8"?>
<D:multistatus xmlns:D="DAV:" xmlns:ns0="DAV:">
<D:response xmlns:lp1="DAV:" xmlns:lp2="http://apache.org/dav/props/" xmlns:g0="DAV:">
<D:href>/dav/%d0%9c%d0%be%d0%b9%20budget/</D:href>
<D:propstat>
<D:prop>
<lp1:resourcetype><D:collection/></lp1:resourcetype>
<lp1:getetag>"1000-6635f6a3cace3"</lp1:getetag>
</D:prop>
<D:status>HTTP/1.1 200 OK</D:status>
</D:propstat>
<D:propstat>
<D:prop>
<g0:getcontentlength/>
</D:prop>
<D:status>HTTP/1.1 404 Not Found</D:status>
</D:propstat>
</D:response>
<D:response xmlns:lp1="DAV:" xmlns:lp2="http://apache.org/dav/props/">
<D:href>/dav/%d0%9c%d0%be%d0%b9%20budget/a%20b%20%c3%a9.yaml</D:href>
<D:propstat>
<D:prop>
<lp1:resourcetype/>
<lp1:getetag>"9-6635f6a3c7904"</lp1:getetag>
<lp1:getcontentlength>9</lp1:getcontentlength>
</D:prop>
<D:status>HTTP/1.1 200 OK</D:status>
</D:propstat>
</D:response>
<D:response xmlns:lp1="DAV:" xmlns:lp2="http://apache.org/dav/props/" xmlns:g0="DAV:">
<D:href>/dav/%d0%9c%d0%be%d0%b9%20budget/sub/</D:href>
<D:propstat>
<D:prop>
<lp1:resourcetype><D:collection/></lp1:resourcetype>
<lp1:getetag>"1000-6635f6a3c3b9b"</lp1:getetag>
</D:prop>
<D:status>HTTP/1.1 200 OK</D:status>
</D:propstat>
<D:propstat>
<D:prop>
<g0:getcontentlength/>
</D:prop>
<D:status>HTTP/1.1 404 Not Found</D:status>
</D:propstat>
</D:response>
<D:response xmlns:lp1="DAV:" xmlns:lp2="http://apache.org/dav/props/">
<D:href>/dav/%d0%9c%d0%be%d0%b9%20budget/.flatplan-vault-0123456789abcdef</D:href>
<D:propstat>
<D:prop>
<lp1:resourcetype/>
<lp1:getetag>"7-6635f6a3cace3"</lp1:getetag>
<lp1:getcontentlength>7</lp1:getcontentlength>
</D:prop>
<D:status>HTTP/1.1 200 OK</D:status>
</D:propstat>
</D:response>
</D:multistatus>
''';

/// Nextcloud 35.0.4, PROPFIND `Depth: 1` of
/// `/remote.php/dav/files/admin/Мой budget/`.
const nextcloudListing = r'''<?xml version="1.0"?>
<d:multistatus xmlns:d="DAV:" xmlns:s="http://sabredav.org/ns" xmlns:oc="http://owncloud.org/ns" xmlns:nc="http://nextcloud.org/ns"><d:response><d:href>/remote.php/dav/files/admin/%d0%9c%d0%be%d0%b9%20budget/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype><d:getetag>&quot;6b2d00602f8be&quot;</d:getetag></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat><d:propstat><d:prop><d:getcontentlength/></d:prop><d:status>HTTP/1.1 404 Not Found</d:status></d:propstat></d:response><d:response><d:href>/remote.php/dav/files/admin/%d0%9c%d0%be%d0%b9%20budget/sub/</d:href><d:propstat><d:prop><d:resourcetype><d:collection/></d:resourcetype><d:getetag>&quot;6b2d005f51795&quot;</d:getetag></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat><d:propstat><d:prop><d:getcontentlength/></d:prop><d:status>HTTP/1.1 404 Not Found</d:status></d:propstat></d:response><d:response><d:href>/remote.php/dav/files/admin/%d0%9c%d0%be%d0%b9%20budget/a%20b%20%c3%a9.yaml</d:href><d:propstat><d:prop><d:resourcetype/><d:getetag>&quot;8bbb3a9cc08615c1fa020bae7b2ed945&quot;</d:getetag><d:getcontentlength>9</d:getcontentlength></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response><d:response><d:href>/remote.php/dav/files/admin/%d0%9c%d0%be%d0%b9%20budget/.flatplan-vault-0123456789abcdef</d:href><d:propstat><d:prop><d:resourcetype/><d:getetag>&quot;7da6f6148f060301ffbc508c1ae4ded2&quot;</d:getetag><d:getcontentlength>7</d:getcontentlength></d:prop><d:status>HTTP/1.1 200 OK</d:status></d:propstat></d:response></d:multistatus>
''';

/// Nextcloud's answer to a create over an existing file (412).
const nextcloudPreconditionFailed = r'''<?xml version="1.0" encoding="utf-8"?>
<d:error xmlns:d="DAV:" xmlns:s="http://sabredav.org/ns">
  <s:exception>Sabre\DAV\Exception\PreconditionFailed</s:exception>
  <s:message>An If-None-Match header was specified, but the ETag matched (or * was specified).</s:message>
  <s:header>If-None-Match</s:header>
</d:error>
''';
