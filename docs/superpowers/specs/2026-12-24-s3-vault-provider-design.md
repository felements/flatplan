# S3-compatible vault provider

Date: 2026-12-24
Status: approved design (design approval delegated to the builder, see the
handoff), revised after a Fable review the same day (appendix B)

## Summary

The fourth remote vault provider. A vault of kind `s3` lives under a folder
(a key prefix) of a bucket on AWS S3, Cloudflare R2, Backblaze B2 or a
self-hosted S3-compatible server such as Garage or SeaweedFS. It plugs into
the existing `RemoteStore` contract; the sync engine does not change.

Requests are signed with AWS Signature Version 4, written in Dart over the
`crypto` package the app already uses, and checked against AWS's published
examples and against botocore, AWS's own Python SDK. No S3 SDK, no platform
channel. Versions are ETags, compared only for equality.

Four things keep a bucket from losing a budget:

- A listing is accepted only when it is unmistakably the complete
  ListObjectsV2 answer for this bucket and folder. Anything else is an
  error, never an empty folder.
- A marker object, `.flatplan-vault`, made when the vault is created, tells
  this folder apart from an emptied, replaced or different one. Without
  it the store refuses to sync instead of deleting the mirror.
- Writes are conditional (`If-Match`, `If-None-Match: *`) and preceded by a
  fresh listing. The connect probe measures, separately for each of the
  three conditions, whether the server honours it. Where one is not, the
  gap is stated (section 5) and the vault list says so.
- A request that misses its deadline is aborted on this side, so this
  client sends no more of it. A PUT the server already received whole can
  still be stored after the abort (section 12).

S3 writes file by file, so a batch can stop halfway. The engine's existing
recovery handles that without losing data. Section 5 states the one visible
trace a half-done batch can leave: a conflict copy holding the user's own
earlier save.

## Why

The README promises that the user owns the files and picks the place, and
that FlatPlan runs no server. Object storage is the most common place people
already pay for or run themselves: an AWS or R2 bucket, a B2 account, a
Garage or SeaweedFS node on a home server. The author confirmed S3 on
2026-12-24, and every choice must still hold when Android and iOS builds
arrive: hence pure Dart over `http`.

## Goals

- An "S3-compatible storage" vault kind with the guarantees the git
  providers give, as far as S3 allows them:
  - a stale write is rejected, never silently applied, for every condition
    the server honours; for one it does not, the write is still checked
    against a listing taken moments before (section 5)
  - a listing is complete and genuine or it is an error: a missing bucket,
    a refused key, a wrong region, a failed page, a bucket listing or a
    proxy page never reads as an empty folder
  - an emptied or replaced folder stops sync instead of emptying the
    mirror
  - nothing the engine pushes is lost if a batch stops halfway
- Least privilege: a key limited to one bucket, or to one folder of it,
  works. The app never lists buckets. The connect form catches a key that
  may only read, or may write but not delete.
- Self-signed certificates through the existing `PinnedClient`.
- Unit tests with a fake server and a loopback server, and an opt-in `s3`
  target in `tool/integration/run.sh` with pinned, maintained server
  images.

## Non-goals

- Listing or creating buckets. The user types the bucket name.
- Multipart uploads, server-side encryption options, storage classes,
  object lock, bucket versioning settings. Period files are a few kilobytes.
- AWS temporary credentials (session tokens, SSO, instance roles). A vault
  uses one long-lived access key. A session token would expire within hours.
- Presets per service. One form serves every server; its help text names
  the values for AWS, R2, B2 and self-hosted servers, and the region is
  prefilled where the endpoint names it.
- Running the S3 integration target in CI. Local runs are enough, as for
  the git providers.
- Sharing code with the WebDAV provider, which is built in parallel. Common
  parts are extracted after both merge (handoff).
- Restoring an emptied folder from a device's mirror. The store refuses to
  sync such a folder (section 5); pushing a mirror back into it is a later
  feature.

## Anti-goals

These would make the work a failure even if it ran:

- Reporting a missing bucket, an access error, a wrong region, an
  interrupted listing or any answer that is not this bucket's listing as an
  empty folder. The engine deletes mirror files that a listing omits.
- Syncing a folder whose marker is gone or changed.
- Following a redirect. A 301 from S3 means another region or endpoint;
  following it would send signed requests to a host the user never chose.
- Computing an ETag locally (as MD5) to skip a request. An ETag is MD5 only
  for some uploads on some servers; it is compared only for equality.
- A "skip certificate verification" switch.
- Requiring `s3:ListAllMyBuckets` or any permission beyond the bucket.
- Deleting before writing within a batch (section 5: a partial batch must
  leave a duplicate rather than a gap).
- A timed-out request left running.

## Decisions

| Question | Decision | Who / why |
|---|---|---|
| Which servers? | **Any server speaking the S3 REST API with SigV4.** Named in the help: AWS S3, Cloudflare R2, Backblaze B2, Garage, SeaweedFS, MinIO. | Handoff. |
| Client? | **Own client over `http`, own SigV4 signer over `crypto`.** | Handoff: pure Dart, no SDK. |
| XML? | **Promote `xml` (7.2.0, already in `pubspec.lock` as a transitive dependency) to a direct dependency.** | My call. ListObjectsV2 and every S3 error are XML; a hand-written parser would have to get entities, CDATA and namespaces right. No new code is downloaded. The WebDAV stream needs XML too: if both add the line, the merge conflict is one line. |
| Version? | **The ETag with `W/` and surrounding quotes removed, compared only for equality.** A listed object without an ETag makes the listing an error. | Handoff. Listings send `"…"` escaped in XML (`&quot;` on Garage, `&#34;` on SeaweedFS, both measured), headers send `"…"`, and a proxy that compresses may weaken it to `W/"…"`: without the normalisation the same object would look changed. The store relies on two properties every named server has: the ETag changes whenever the content does, and a write's answer carries the ETag its listing will show. If the second fails, the next pull reads the file once more and records the listed ETag, with nothing lost. |
| Is this the bucket's listing? | **Only a `ListBucketResult` whose `<Name>` is the bucket (where sent), whose `<Prefix>` is the prefix sent, with `<IsTruncated>` present and `true` or `false`.** | Review finding 1. A virtual-hosted request that the server does not route as a bucket gets `ListAllMyBucketsResult` with 200 (measured on Garage and SeaweedFS); a captive portal or proxy answers 200 with its own page. Both servers echo `Name` and `Prefix` (measured). |
| Bucket and folder identity? | **A marker object `<prefix>.flatplan-vault` holding a random id, made at Create (or adopted when the folder already has one). Its id and ETag are stored in the vault's settings. Every listing must show it with that ETag, or with content of that id; otherwise sync stops with `S3FolderChanged`.** | Review finding 2; my call on the mechanism. S3 has no bucket id. Without a marker, a lifecycle rule, an "Empty bucket" click, a reinstalled server or a key whose bucket alias points elsewhere would empty every device's mirror. The git stores refuse the same case by repository id. |
| Stale-write protection? | **Conditional headers on every write, after a fresh full listing and the five stale checks the git stores make.** A 412, a 409 or a missing object under `If-Match` is a `RemoteConflict`. | Handoff; section 5. |
| How is each condition known? | **Three findings, measured by the connect probe and stored separately: `put_if_match`, `put_if_none_match` and `delete_if_match`, each `honoured`, `ignored` or `refused`.** | Review finding 3. Garage ignores all three; SeaweedFS honours all three (both measured); R2 documents the two PUT conditions and not the DELETE one. One flag would claim what was not measured. |
| A condition the server refuses (501, 400 or 405 in the probe)? | **Never sent. A 501 at sync time turns off only that condition for the rest of the store's life, and the write is sent again without it.** | My call. A DELETE answer never changes how PUTs are sent. Without the condition, the listing check made moments before still stands. |
| A condition the server ignores? | **Still sent.** It costs nothing, and a server that starts honouring it protects the vault at once. The vault list shows the notice of section 5 while any condition is not honoured. | My call. |
| Order within a batch? | **Puts of files other than `.yaml` first, then `.yaml` puts, then every delete.** | My call. A rename is a put plus a delete (`PeriodRepository` re-saves a legacy `<id>.yaml` under its new name and deletes the old one). Stopping after the delete would leave the period nowhere; stopping after the put leaves a duplicate that the next push removes. `current_stats.md` goes first because a half-done batch that wrote a period file can leave a conflict copy (section 5), and one that wrote only `current_stats.md` leaves none. |
| A put whose answer has no ETag? | **Return no version for that name.** The engine then leaves it dirty, and the next pull reads the listed version and adopts it by content. | My call. A HEAD or listing after the put could return a newer write by another device, and the baseline would then pair their version with our content: their edit would never be read. Every named server returns the ETag. |
| Timeout? | **30 seconds for the whole exchange, after which the request is aborted** (`http.AbortableRequest`), not abandoned. | Review finding 4. An abandoned PUT can still be delivered after the user's next save was pushed, and on a server that ignores conditions it would then overwrite it. Aborting closes the connection, so this client sends no more of the request; it does not reach into the server, which may already have stored a PUT it received whole. Section 12 states that gap. |
| Which names are synced? | **Names directly under the prefix that pass the vault workspace's name rule (`assertSafeName`) and do not start with `.`.** Others are skipped. | Review finding 5. A key `budget/..` would address the bucket itself, a `\` or an empty name would stop the mirror write on every device. FlatPlan never writes a name starting with `.`, so skipping them (`.DS_Store`, the marker, probe objects) cannot drop a file this device synced: a skipped name never enters any baseline. |
| Objects that cannot be period files? | **A listed object over 4 MiB, or one that is not UTF-8, stops sync with a problem naming it (`S3ObjectTooLarge`, `S3ObjectNotText`).** | Review finding 5. Skipping by size or content is not safe: a skipped name the baseline holds would be deleted from the mirror. Period files are a few kilobytes. |
| Addressing? | **Both, chosen in the form: path style (`endpoint/bucket/key`) or virtual-hosted style (`bucket.endpoint/key`).** The form preselects virtual-hosted for `*.amazonaws.com` and path style for everything else. Virtual-hosted style is refused for an IP-literal or `localhost` endpoint, a bucket with dots over https, and a bucket with capitals. | Handoff; review finding 12. AWS prefers virtual-hosted; Garage, SeaweedFS and MinIO setups usually use path style; R2 and B2 take both. The refused cases cannot work as host names (a dotted bucket breaks the wildcard certificate). |
| Endpoint path? | **None.** An endpoint is scheme, host and optional port. | Review finding 11. No named server serves S3 under a sub-path, a proxy that strips one breaks the signature, and neither test server could exercise it. |
| Region? | **Required. Prefilled from `s3.<region>.amazonaws.com`, `s3.<region>.backblazeb2.com` and `*.r2.cloudflarestorage.com` (`auto`) when the field is empty.** A wrong one is reported with the region the server names. | SigV4 signs with it. Garage's default setup uses `garage`, most other self-hosted servers `us-east-1`. |
| Secret? | **The secret access key in `VaultSecrets` only, under `secret_access_key`. The access key ID is a setting.** | Handoff. The ID is not secret: it names the key in every request's `Authorization` header and in server logs. |
| What can be edited later? | **Name, key (ID and secret) and trusted certificate.** Endpoint, region, addressing, bucket and folder are fixed. Replacing the key runs the listing, the marker check and the probe again. | Same rule as the git providers: the mirror and journal belong to one remote location. The marker check makes a replacement key that sees another bucket fail. |
| Plain `http://`? | **Allowed, with the Gitea form's helper text. When the user typed no scheme and the TLS handshake fails, the form suggests typing `http://`.** | Self-hosted Garage and SeaweedFS often run on a LAN without TLS. Over plain HTTP the secret key never travels, but the files do, the answers can be forged, and a captured request can be replayed for 15 minutes. |
| Listing encoding? | **No `encoding-type=url`.** A key whose characters XML cannot carry makes the page an error. | My call. Garage percent-encodes keys and the prefix when asked; SeaweedFS ignores the parameter (both measured), and servers differ on `+` for a space. A wrong decoding would address another key. The error is loud and blocks nothing a user would create. |
| Test servers? | **Garage v2.6.0 over plain HTTP and SeaweedFS 4.59 over HTTPS with a self-signed certificate of its own.** Opt-in targets `garage` and `seaweedfs`; `s3` runs both. | Handoff: MinIO stopped publishing free images in October 2025. Garage ignores every condition and SeaweedFS honours every condition (measured), so together they exercise both paths. AWS, R2 and B2 are listed as untested. |

## Approaches considered

1. **Own client and signer over `http` (chosen).** About 500 lines of
   signer and API client, testable against fixed vectors, a fake server and
   a loopback server. Every request is visible and nothing reaches the
   network that the store did not build.
2. **A Dart S3 package** (`minio`, `aws_s3_api`). Rejected: the handoff
   rules out an SDK; these packages bring generated code or other servers'
   assumptions (bucket listing, retries that follow redirects), and their
   maintenance is uneven.

For stale writes:

1. **Conditional headers, after a fresh listing, puts before deletes
   (chosen).** Exact for each condition a server honours; for the others,
   as safe as a listing taken moments before allows.
2. **Refuse servers without conditional writes.** Rejected: it would rule
   out servers the handoff asks to support, Garage among them, and B2 does
   not document the headers.
3. **A lock object in the bucket.** Rejected: taking a lock safely needs
   the very conditional write that is missing, and a phone that dies
   holding the lock blocks every other device.
4. **A new key per version** (append-only objects). Rejected: the bucket
   would stop holding plain period files.

For folder identity:

1. **A marker object with a random id (chosen).** One small object, read
   only when its ETag changes; the listing the store makes anyway shows
   it.
2. **No identity, warn in the help.** Rejected: the user would learn of a
   lifecycle rule only when their mirror empties.
3. **Refuse a listing that shares no name with the baseline.** Rejected as
   the only guard: a folder that lost some files passes it, and a new
   vault has no baseline.

## 1. Vault location and secrets

`VaultLocation.remote(kind: 's3', settings: {...}, secretNames:
['secret_access_key'])`. Settings keys, all non-secret:

| key | example | notes |
|---|---|---|
| `endpoint` | `https://s3.eu-central-1.amazonaws.com` | Scheme, host and optional port; no path, query or fragment. `https://` is added when no scheme is typed. Plain `http://` is allowed. |
| `region` | `eu-central-1` | trimmed, required |
| `bucket` | `family-budget` | required; no `/`, no whitespace |
| `folder` | `budget` | no leading or trailing slash, repeated slashes collapsed; no `.` or `..` segment (`Uri.parse` would drop it and address another key); empty means the bucket root |
| `addressing` | `path` or `virtual_host` | |
| `access_key_id` | `AKIA…` | trimmed, required |
| `cert_fingerprint` | `AB:CD:…` | as for the git providers; absent when the system trust store is used |
| `marker_id` | 32 hex digits | the content of `.flatplan-vault` |
| `marker_etag` | `d41d8…` | its ETag when last seen |
| `put_if_match`, `put_if_none_match`, `delete_if_match` | `honoured` | each `honoured`, `ignored` or `refused` (section 6). Every vault this build creates has all three; a hand-edited file without one reads it as `ignored`, which shows the notice and still sends the condition. |

`S3Settings` (`sync/s3/s3_settings.dart`) is the typed view, with
`fromSettings`, `toSettings`, `copyWith`, `normalizeEndpoint`,
`isValidEndpoint`, `normalizeFolder`, `isValidFolder`, `isValidBucket`,
`defaultAddressingFor(endpoint)`, `regionFor(endpoint)`,
`virtualHostProblem()`, `requestHost`, `keyOf(name)`, `prefix`,
`markerKey`, `allConditionsHonoured` and `locationLine`.

- `prefix` is `''` for the root, else `'<folder>/'`. `keyOf(name)` is
  `prefix + name`; `markerKey` is `keyOf('.flatplan-vault')`.
- `requestHost` is the endpoint host for path style and `<bucket>.<host>`
  for virtual-hosted style. It is the host the pinned client trusts.
- The location line is `<endpoint host> · <bucket>/<folder>`, with
  `/<folder>` omitted for the root: `s3.eu-central-1.amazonaws.com ·
  family-budget/budget`.

Secrets reuse `SecureVaultSecrets` unchanged: the secret is written first,
the registry entry second, as for the other providers. On a key change the
secret and the `access_key_id` setting change together. A crash between the
two leaves a new secret beside the old ID, which the server answers with
`SignatureDoesNotMatch`; that shows as "the secret key does not match", and
the user enters the key again. Nothing is synced with the wrong key in
between.

## 2. Signature Version 4

`sync/s3/sigv4.dart`, provider-neutral apart from its default service name
`s3`. A pure function of the request and a clock:

```dart
class SigV4Signer {
  SigV4Signer({required accessKeyId, required secretAccessKey, required region,
               service = 's3', DateTime Function()? now});
  /// The headers to add: x-amz-date, x-amz-content-sha256, authorization.
  Map<String, String> sign({required String method, required Uri uri,
      Map<String, String> headers, List<int> body});
}
String sigV4Encode(String value, {bool keepSlash = false});
String canonicalHost(Uri uri);
```

- **Canonical URI:** the path exactly as sent, each segment percent-encoded
  once (RFC 3986 unreserved characters `A–Z a–z 0–9 - _ . ~` kept), slashes
  kept, no double encoding: S3's rule, which differs from the other AWS
  services. `Uri.parse` removes `.` and `..` segments (also `%2E%2E`) before
  anything is signed, which is why such names are never addressed (section
  1, section 5).
- **Canonical query:** every parameter encoded the same way (`/` encoded
  too), sorted by encoded name, then value; `name=` for an empty value.
- **Canonical headers:** `host` plus every header the request sets that is
  signed, names lower-cased, values trimmed with inner runs of spaces
  collapsed, sorted. Signed: `host`, `x-amz-date`, `x-amz-content-sha256`,
  `content-type`, `if-match`, `if-none-match` and any other `x-amz-*`.
  `user-agent`, `content-length` and `accept-encoding` are left out: the
  HTTP stack sets or changes them. The `host` value is what `dart:io`
  sends: the host, with `:<port>` only for a port that is not the scheme's
  default, an IPv6 literal in brackets.
- **Payload:** the SHA-256 of the body is signed (`x-amz-content-sha256`),
  never `UNSIGNED-PAYLOAD`. Bodies are small, and the signature then covers
  the content as well.
- **Key:** HMAC-SHA256 chain `AWS4<secret>` → date → region → service →
  `aws4_request`; scope `<yyyyMMdd>/<region>/<service>/aws4_request`.
- **Header:** `AWS4-HMAC-SHA256 Credential=<id>/<scope>,
  SignedHeaders=<names>, Signature=<hex>`.

The API client builds the URL string itself with the same encoder and hands
the signer exactly the path and query it sends, so the two cannot drift
apart. `Uri.parse` keeps these encodings as they are (uppercase hex,
unreserved characters never encoded), which a test asserts.

**Test vectors.**

- AWS's generic signing test suite (`awslabs/aws-c-auth`,
  `tests/aws-signing-test-suite/v4`: `get-vanilla`,
  `get-vanilla-query-order-key-case`, `post-x-www-form-urlencoded`), copied
  verbatim with their canonical requests, strings to sign and signatures.
  They lack `x-amz-content-sha256`, so they test the canonical request, the
  string to sign and the key chain, not `sign()`.
- The four worked examples of the S3 API Reference ("Signature Calculations
  for the Authorization Header: Transferring Payload in a Single Chunk":
  bucket `examplebucket`, 2013-05-24): GET Object with a `Range` header,
  PUT Object `test$file.text`, GET Bucket lifecycle and GET Bucket list
  objects. The page could not be fetched as text on 2026-12-24 (the
  documentation site served an empty page to the fetcher). The four
  signatures are the published ones, which other S3 clients hold as test
  vectors too. The last two go through `sign()`, the client's entry point.
- S3 cases the examples do not cover (a non-ASCII key with spaces, a
  virtual-hosted listing with an encoded continuation token, an empty
  prefix, a non-default port, `If-Match`, `If-None-Match`), computed once
  with botocore 1.45.8's `S3SigV4Auth` by `tool/s3/sigv4_vectors.py` and
  held in `test/fixtures/s3/sigv4_botocore.json`.
- A loopback test: a `dart:io` `HttpServer` on 127.0.0.1 receives requests
  sent through a real `IOClient` and recomputes each signature from the
  headers it received. This proves what `dart:io` puts on the wire (`Host`
  with the port, no added signed header), which `MockClient` cannot.

The integration target then checks the signer against two real servers.

## 3. `S3Api`

A thin client in `sync/s3/s3_api.dart`. Every request carries the signed
headers of section 2 and has `followRedirects = false`. It is an
`http.AbortableRequest` whose abort trigger fires after 30 seconds for the
whole exchange. The future is also bounded by the same deadline, for
clients that ignore the trigger.

| method | request | notes |
|---|---|---|
| `listPage(prefix, {token})` | `GET <bucket>?continuation-token=…&delimiter=%2F&list-type=2&prefix=<prefix>` | returns the page's objects (key, ETag, size), its common prefixes, `isTruncated` and `nextToken` |
| `listFolder(prefix)` | `listPage` until done | see below |
| `getObject(key)` | `GET <bucket>/<key>` | body bytes and the ETag header, if any |
| `putObject(key, content, {ifMatch, ifNoneMatch})` | `PUT <bucket>/<key>` with the content type by extension and the condition | returns the response's ETag, or null when it has none |
| `deleteObject(key, {ifMatch})` | `DELETE <bucket>/<key>` | |

`<bucket>` is `/<bucket>` in path style. In virtual-hosted style the
bucket is in the host, and the path is `/` for a listing and `/<key>` for
an object.

`listPage` accepts the answer only when:

- the root element is `ListBucketResult`;
- `<Name>`, where present, is the bucket;
- `<Prefix>` is present and equals the prefix sent (an empty element for
  the root);
- `<IsTruncated>` is present and reads `true` or `false`;
- every `<Contents>` has a `<Key>` starting with the prefix, a non-empty
  `<ETag>` and a `<Size>`;
- every `<CommonPrefixes>` has a `<Prefix>` starting with the prefix.

Anything else is `RemoteUnexpectedAnswer(provider: s3)`.

`listFolder` follows `NextContinuationToken` while `IsTruncated` is `true`.
It throws `S3PartialListing` when a truncated page carries no token, when a
token repeats, or after 1000 pages (a million keys). It always sends
`prefix=<folder>/&delimiter=/` for the folder and never lists anything
else, so a key whose policy allows `s3:ListBucket` only with
`s3:prefix = <folder>/` works.

Content type: `application/yaml; charset=utf-8` for `.yaml`,
`text/markdown; charset=utf-8` for `.md`, `text/plain; charset=utf-8`
otherwise, so a bucket browser shows the files as text.

XML is read by local element name, so a server that omits S3's namespace
reads the same.

### Response mapping

Network failures map as for Gitea: socket errors, handshake failures,
timeouts, aborts and `ClientException` and `HttpException` are
`RemoteUnreachable`. A handshake failure where the pinned client recorded a
certificate is `CertificateRejected`. Answers, read from the status and the
error body's `<Code>` and `<Message>`:

| answer | becomes |
|---|---|
| 2xx with a body that is XML but not this folder's listing (another root element, another bucket or prefix, no `IsTruncated`, an entry without `Key`, `ETag` or `Size`, a subfolder without `Prefix`, a key outside the prefix) | `S3UnexpectedAnswer(fault, value)`: the fault by name, and the server's own word where there is one (the root element, the bucket, the prefix, the key) |
| 2xx with a body that is not XML | `RemoteUnexpectedAnswer(provider: s3, detail)`, the XML parser's message as the detail, as for the git providers |
| 3xx | `S3WrongRegion(bucket, region)` when `x-amz-bucket-region` or the body's `<Region>` names a region; else `RemoteRedirected(provider: s3, status, location)`. Never followed. |
| 400 `AuthorizationHeaderMalformed` with a `<Region>` | `S3WrongRegion(bucket, region)` |
| `SignatureDoesNotMatch` at any status; 403 `AccessDenied` "Invalid signature" (Garage v2.6.0, measured) | `S3KeyRejected(reason: signatureMismatch, accessKeyId)` |
| `RequestTimeTooSkewed` at any status | `S3ClockSkewed(host)` (SeaweedFS answers it for a clock 20 minutes off; Garage v2.6.0 accepted that, measured) |
| 401 with any other S3 `<Code>`; `InvalidAccessKeyId`; 403 `AccessDenied` "No such key" (Garage v2.6.0, measured) | `S3KeyRejected(reason: unknownKey, accessKeyId)` |
| 403 anything else (`AccessDenied`, `AllAccessDisabled`, a 403 without a body) | `S3AccessDenied(operation, bucket, key, detail)` where operation is list, read, write or delete by the request |
| 404 `NoSuchBucket` | `S3BucketMissing(bucket)` |
| 401 without an S3 `<Code>` (a proxy's login) | `RemoteRequestFailed(provider: s3, status, detail)` |
| 429, 500, 502, 503 (`SlowDown` included), 504 | `RemoteUnreachable(reason: busy)`: S3 asks clients to retry 500 `InternalError` |
| anything else | `RemoteRequestFailed(provider: s3, status, detail: "<Code>: <Message>")` |

The rows are checked in this order. The two specific codes come before the
catch-all 401 row, because a server may send either with 401, and "unknown
key" would then send the user after the wrong field.

A server that words its errors differently from AWS and Garage maps a
refused key to `S3AccessDenied`. That text therefore says to check the key
as well as its permissions.

The store reads three more answers for writes, on top of these: 412, 409,
and 404 `NoSuchKey` under `If-Match` are `S3PreconditionFailed(key)`; 501
under a condition is `S3ConditionsNotImplemented`. A 404 `NoSuchKey`
without a condition, on a read or a delete, is `S3NoSuchKey(key)`: a read
makes it `SyncKeptChanging`, a delete takes it as done, and the marker read
takes it as a missing marker. On a listing or a put it is not an object's
answer but a broken request, so it is `RemoteRequestFailed`: the exception
never leaves the API where no caller reads it. All three are internal
exceptions the store and the connect controller turn into their own
outcome (sections 5 and 6).

For the integration test of a listing over several pages, `S3Api` takes a
test-only `listPageSize`, sent as `max-keys`; the app never sets it, so the
server's own page size (1000 on AWS) applies.

## 4. Sync problems and connect problems

New `SyncProblem` subtypes, appended after the existing ones in
`sync_problem.dart`, each with its JSON kind in `_fromMap`. They carry `s3`
in their names so that no class can clash with what the WebDAV stream adds
at the same time.

| class | kind | fields | attention |
|---|---|---|---|
| `S3KeyRejected` | `s3_key_rejected` | `reason` (`unknownKey`, `signatureMismatch`), `accessKeyId` | yes |
| `S3AccessDenied` | `s3_access_denied` | `operation` (`list`, `read`, `write`, `delete`), `bucket`, `key`, `detail?` | yes |
| `S3BucketMissing` | `s3_bucket_missing` | `bucket` | yes |
| `S3WrongRegion` | `s3_wrong_region` | `bucket`, `region?` | yes |
| `S3ClockSkewed` | `s3_clock_skewed` | `host` | yes |
| `S3PartialListing` | `s3_partial_listing` | `bucket`, `folder` | yes: the page cap and a server that drops tokens do not heal by retrying |
| `S3FolderChanged` | `s3_folder_changed` | `bucket`, `folder`, `change` (`markerMissing`, `markerReplaced`) | yes |
| `S3ObjectTooLarge` | `s3_object_too_large` | `bucket`, `key`, `size` | yes |
| `S3ObjectNotText` | `s3_object_not_text` | `bucket`, `key` | yes |
| `S3UnexpectedAnswer` | `s3_unexpected_answer` | `fault` (`notAListing`, `otherBucket`, `otherPrefix`, `noTruncationFlag`, `entryIncomplete`, `subfolderIncomplete`, `keyOutsideFolder`, `probeObjectExists`), `value?` | no, as `RemoteUnexpectedAnswer`: a captive portal or a proxy can heal |

`RemoteProvider` gains `s3`, appended, and its doc comment says "the
service a remote vault lives on" instead of naming git hosts. Every
existing text that selects on the provider has an `other` branch ("The
server …"), which is right for S3, so no existing text changes:
`RemoteRequestFailed`, `RemoteUnexpectedAnswer` and `RemoteRedirected`
carry `provider: s3` as they are. The existing `RemotePartialListing` text
names GitHub, so S3 has its own `S3PartialListing`, worded for a bucket,
rather than a changed GitHub text.

The texts, in short:

- unknown key: the server does not know the access key; replace it in the
  vault settings
- signature mismatch: the server did not accept the signature, so the
  secret key is wrong or a proxy changes the requests; check the key in
  the vault settings
- access denied: the key may not list / read / write / delete
  `<bucket>/<key>`; give it that permission or check the key in the vault
  settings, with the server's words in parentheses when it sent any
- wrong region: the bucket is in region X; create a new vault with that
  region and its endpoint
- folder changed: the folder's `.flatplan-vault` marker is gone (the folder
  was emptied or replaced, a lifecycle rule expired its files, or the key
  sees another bucket) or belongs to another vault, so FlatPlan will not
  sync it; turn off a lifecycle rule that expires the folder's files and
  create a new vault for it
- too large / not text: name the object; move it out of the vault's folder
- unexpected answer: one sentence per fault, quoting the server's word, and
  that FlatPlan does not sync with an answer it cannot trust. Built in the
  renderer, not in `S3Api`: the earlier draft put English fragments into
  `RemoteUnexpectedAnswer.detail`, which no translation could reach.

A server's `detail` quoted in parentheses loses a full stop it ends in
(`inParentheses` in `sync_texts.dart`), so Garage's "Operation is not
allowed for this key." no longer reads "key.).".

New `ConnectProblem` subtypes in `connect_problem.dart`, appended, for what
only the S3 form says:

- `ConnectS3FieldMissing(field)`: an empty endpoint, region, bucket,
  access key ID or secret access key, named by the field.
- `ConnectS3FieldInvalid(field)`: an endpoint that is not `http(s)://host
  [:port]`, a region or a bucket with anything but letters, digits, `.`,
  `-` and `_` (a bucket also not `.` or `..` alone: anything else could
  move the request to another path or host), a folder with a `.` or `..`
  segment.
- `ConnectS3VirtualHostUnsuitable(reason)`: virtual-hosted style with an
  IP or `localhost` endpoint, a bucket with dots over https, or a bucket
  with capitals or `_`, which no host name holds.
- `ConnectS3KeyRejected(reason)`: the connect form's wording of
  `S3KeyRejected` ("Check it and try again" instead of "Replace it in the
  vault settings").
- `ConnectS3TlsTryHttp(host, detail)`: a TLS failure when the user typed
  no scheme; suggests typing `http://`.
- `ConnectS3KeyReadOnly(detail?)`: the probe could not write.
- `ConnectS3KeyCannotDelete(detail?)`: the probe could write but not
  delete; its object stays, hidden from sync by its leading dot, and the
  text says so.
- `ConnectS3MarkerUnreadable(detail)`: the folder has a `.flatplan-vault`
  that is not a marker FlatPlan wrote.
- `ConnectS3OtherVault`: a replacement key sees a marker of another vault
  at the stored location.
- `ConnectS3WrongRegion(bucket, region?)`: the create form's wording of
  `S3WrongRegion` ("Enter that region" instead of "Create a new vault":
  the form can still change it). The edit form keeps the sync wording.

Every other failure during connect is `ConnectRemoteFailed(problem)` and
reads as the sync status reads it. The texts go into `app_en.arb` only; the
renderers in `sync_texts.dart` and `connect_texts.dart` gain one case each.

## 5. `S3RemoteStore`

`sync/s3/s3_remote_store.dart`. Names are file names directly inside the
vault folder.

`listTree()`:

1. `api.listFolder(prefix)`.
2. The marker check. The listing must hold `markerKey`. Its ETag is
   compared with `marker_etag`; when they differ, the marker is read and
   its content compared with `marker_id`. A missing marker is
   `S3FolderChanged(markerMissing)`, other content
   `S3FolderChanged(markerReplaced)`. A changed ETag over the same content
   (a copied bucket) is accepted: the store keeps the new ETag for its own
   life, and the settings keep the old one, so each later store reads the
   marker once.
3. Keep objects whose name (the key after the prefix) passes the
   workspace's name rule and does not start with `.`; common prefixes
   (subfolders) are ignored.
4. Any kept object over 4 MiB is `S3ObjectTooLarge`.
5. Return `name → etag`. A folder with only its marker is `{}`.

`read(name)`: `api.getObject(keyOf(name))`. A body that is not UTF-8 is
`S3ObjectNotText`. The version is the response's ETag, or the empty string
when it has none: the engine records the listing's version, never the
read's. A 404 `NoSuchKey` (deleted by another device since the listing)
is `SyncKeptChanging`, which the next sync clears.

`writeBatch(changes)`:

0. Drop every change whose name `listTree` would skip (the marker, a probe
   object, `.DS_Store`, a name with `/`). The engine never asks for one,
   since it only writes names the listing or the mirror gave it, but the
   store is the last place that can stop a put over `.flatplan-vault`. A
   batch with nothing left sends nothing and returns `{}`.
1. `listTree()` for the current ETags (and the marker check).
2. The git stores' five stale checks: a put with no expected version of a
   name that exists, a put whose expected version differs from the listed
   one (or whose name is gone), a delete whose expected version differs (or
   whose name is gone). Any stale name: throw `RemoteConflict(names)` and
   send nothing.
3. The puts, files other than `.yaml` first, then `.yaml` files, each in
   batch order: `If-None-Match: *` for a new name, `If-Match: "<expected>"`
   for an existing one, unless that condition is `refused`.
4. Then every delete: `If-Match: "<expected>"` unless `delete_if_match` is
   `refused`.
5. A write answered `S3PreconditionFailed` throws `RemoteConflict([name])`
   at once. What the batch wrote before stays written; the engine's next
   round lists it and adopts it by content (vault design, "Recovery after a
   partial, non-atomic push").
6. A write answered `S3ConditionsNotImplemented` is sent once more without
   its condition, and that one condition is off for the rest of the store's
   life.
7. Return `name → etag` for every put whose answer had an ETag.

### What a half-done batch leaves

When a batch stops after some puts (a later write fails, the app is
closed, the network drops), the files it wrote are on the server with
their new content, and the mirror still has them dirty. If the next sync
runs before the user changes those files again, its pull finds the same
content and adopts it: nothing shows. If the user saves one of them again
first, the pull finds remote content (this device's earlier save) that
differs from the local one. The engine then keeps the newer local file and
writes the earlier save as `<name>.conflict-<stamp>.yaml`, which syncs to
every device. No data is lost, but the user sees a conflict copy of their
own earlier save. The git stores cannot leave this, as a commit is atomic.
Putting `current_stats.md` before the period files keeps the common batch
(one period plus the stats) from leaving it when the stats write fails.

A put whose answer had no ETag stays "1 change pending" until the next
sync, whatever triggers it.

### What a server without conditional writes leaves open

For each condition a server honours, two devices can never overwrite each
other's change through it: the second write gets 412 and its engine pulls,
resolves and pushes again.

For a condition the server ignores or refuses, the listing in step 1 is the
only check. A change another device writes after that listing and before
this device's write of the same file is lost:

- An update (`If-Match`) overwrites the other device's update on the
  server. The other device's engine then pulls this device's version over
  its own, as its file is no longer dirty. Its change survives only if a
  conflict copy was made.
- A create (`If-None-Match`) of the same name on two devices, as when both
  start the same next period at once, keeps whichever write came last.
- A delete (`If-Match` on DELETE) can remove a file another device just
  updated. That device, being clean, then deletes its copy too.

The window is the time between the listing and the write, normally well
under a second, and it needs two devices pushing the same file at the same
moment. While any condition is not honoured, the vault list shows a notice
under the vault: "This server does not check for changes made at the same
moment. Avoid editing the same period on two devices at once." The connect
form shows the same line before Create. Bucket versioning, where the server
offers it, keeps the overwritten copy.

### Eventual consistency

AWS S3 (since December 2020), R2, B2, Garage in its default consistency
mode and a single-filer SeaweedFS are strongly consistent for listings and
reads after a write. A server that is not (Garage set to a degraded
consistency mode, SeaweedFS with several filers) can show an old listing
or old content:

- A just-pushed file can look deleted, and the mirror drops it until the
  listing catches up. The remote copy is not touched.
- An old ETag can make a pull read old content over the mirror; an edit
  made meanwhile ends as a conflict copy.
- On a server that also ignores conditions, a write checked against a
  lagging listing is an unchecked overwrite.

Recorded as a limit; nothing is built for it.

Registration: `s3StoreFactory` in `sync/s3/s3_provider.dart`, registered
under `s3` in `remoteStoreRegistryProvider` after GitHub. Opening a vault
makes no request.

## 6. Connect flow

### Controller

`S3ConnectController` (`providers/s3_connect_controller.dart`), a
`ChangeNotifier` like the others, built by the form with an API factory
from `s3ApiFactoryProvider`, which tests override with a `MockClient`. It
follows `GiteaConnectController`'s structure: `_run` with a busy counter,
sequence numbers that drop stale answers, a pending certificate offer.

There is no repository picker, so there is no wizard of steps. The form is
one column:

```
Endpoint        [ https://s3.eu-central-1.amazonaws.com ]
Region          [ eu-central-1 ]   Addressing [ Virtual-hosted style ▾ ]
Bucket          [ family-budget ]  Folder     [ budget ]
Access key ID   [ AKIA… ]
Secret access key [ •••••••• ]                        [Connect]
▸ Where to find these
✓ 3 period files found
  Also holds 2 other files, which will be synced too.
  This server does not check for changes made at the same moment. …
Name            [ family-budget ]                     [Create vault]
```

The folder is on the first screen, not after Connect: a key limited to one
folder (an IAM policy with an `s3:prefix` condition) may list only there, so
the first request has to be the folder's listing.

`connect(secret)` does nothing while another check runs: Enter in the
secret field starts one as Connect does, and two probes at once would each
read the other's object. When the region is empty it is prefilled first,
before the run starts: a prefilled region is a field change, and inside
the run it would make the run drop its own answer as stale. Then:

1. Each required field is checked (`ConnectS3FieldMissing`), then the
   endpoint, bucket and folder rules (`ConnectS3FieldInvalid`), then the
   virtual-hosted rules (`ConnectS3VirtualHostUnsuitable`).
2. `api.listFolder(prefix)` with the typed settings. This proves the
   endpoint, the certificate, the region, the bucket, the key, the secret
   and the list permission in one request. `CertificateRejected` sets
   `pendingCertificate`; "Trust" stores the fingerprint and reruns, as for
   the git providers. `S3KeyRejected` becomes `ConnectS3KeyRejected`; a TLS
   failure with an assumed `https://` becomes `ConnectS3TlsTryHttp`;
   `S3WrongRegion` becomes `ConnectS3WrongRegion`; every other failure
   becomes `ConnectRemoteFailed`. An object the store would
   refuse (too large) fails here with the store's problem.
3. When the listing holds `.flatplan-vault`, it is read. Content that is
   not 32 hex digits is `ConnectS3MarkerUnreadable`; otherwise its id and
   ETag are kept for Create.
4. The probe below, on the typed folder.
5. On success the controller is connected and shows the folder check: the
   period files (names ending `.yaml`, not `.conflict-`) with their count;
   "no period files yet" when the folder holds only other files, its
   marker or subfolders; "it will be created on first sync" when nothing
   is under the prefix. A separate line counts the other files the store
   would sync. The conditions line shows when any condition is not
   honoured.

Changing the endpoint, region, addressing, bucket, folder or access key ID
after connecting drops the connection, and the user presses Connect again.
Changing the endpoint, bucket or addressing changes the request host, so
it also drops the pinned fingerprint and any pending offer: a pin can only
be saved for the host it was offered by (as `_serverChanged` guards in the
Gitea controller).

### The probe

Run by Connect, after the listing, on an object `<prefix>.flatplan-probe-
<16 random hex>`, empty. Each step settles one fact. A 403 the mapping
reads as `S3KeyRejected` is that problem; any other unexpected answer is
`ConnectRemoteFailed` (after the cleanup below).

| step | request | answer → finding |
|---|---|---|
| P1 | `PUT` with `If-None-Match: *` | 2xx: may write. 501, 400 or 405: `put_if_none_match = refused`, and P1 is sent again without the condition. 403 (`S3AccessDenied`) on the plain or conditional put: `ConnectS3KeyReadOnly(detail)`, nothing else is sent. 412: `S3UnexpectedAnswer(probeObjectExists)`, since a name of 16 random hex digits cannot exist, so the server's 412 says nothing about a condition. |
| P2 | the same `PUT` again, if not refused | 412: `put_if_none_match = honoured`; 2xx: `ignored`; 501, 400, 405 or 403: `refused`. |
| P3 | `PUT` with `If-Match: "00000000000000000000000000000000"`; when that is 412, the `PUT` again with `If-Match: "<the ETag the listing shows>"` | Wrong ETag 412 and right ETag 2xx: `put_if_match = honoured`. Wrong ETag 2xx: `ignored`. 501, 400, 405 or 403 to either, or 412 to the right ETag, or no ETag listed: `refused`. A server that answers 412 to every `If-Match` would otherwise read as honouring it, and every sync update would then fail as a conflict. |
| P4 | `DELETE` with the same wrong `If-Match` | 412: honoured so far, settled by P5; 2xx: `delete_if_match = ignored`, and the object is gone (delete proven); 501, 400, 405 or 403: `refused`. |
| P5 | if the object still exists: when P4 was 412, `DELETE` with `If-Match: "<the listed ETag>"`; then, if the object is still there, a plain `DELETE` | Right ETag 2xx: `delete_if_match = honoured`; 412, 501, 400 or 405: `refused`. A plain delete's 2xx: may delete. 403: `ConnectS3KeyCannotDelete(detail)`. 404 `NoSuchKey`: gone. |

A 403 in P2 to P4 is read as a refused condition rather than a missing
permission. AWS documents bucket policies that allow or deny writes by the
`s3:if-match` and `s3:if-none-match` keys, and P5 settles the delete
permission on an existing object either way. B2's S3 DELETE hides the file
instead of deleting it, which P5 sees as a success.

Cleanup: whenever P1 wrote the object and a later step fails, one plain
DELETE is tried before the error shows. If that is refused too, the object
stays. Its name starts with a dot, so no store or loader ever syncs it, and
`ConnectS3KeyCannotDelete` says it was left.

The right ETag is read from a listing, not from the PUT's answer: the
listing's ETag is what the store sends at sync, and a server whose PUT
answer has none is still probed. On Garage the probe finds every condition
`ignored` (P4 deletes the object); on SeaweedFS every condition `honoured`
(P5 deletes it). Both measured.

### Create

`prepareCreate()`, run by Create before anything is saved:

1. The folder is listed again, not taken from Connect, which may be
   minutes old. With a marker there (read and checked as in step 3 of
   connect): adopt its id and ETag. Another device may have created the
   vault since Connect, and on a server that ignores `If-None-Match` a
   marker written on the strength of the old listing would replace that
   device's, which then stops syncing for good with "the marker was
   replaced".
2. Otherwise `PUT .flatplan-vault` holding a new random id (32 hex digits
   and a newline) with `If-None-Match: *` (unless refused). A 412 means
   another device just made one: it is read and adopted. A 501 (the server
   refuses the condition after all, though the probe found it honoured)
   sends the PUT once more without it; the listing a moment before is the
   check. Then the folder is listed once more and the marker's listed ETag
   is the one stored. The listed ETag is the one every later listing
   compares with.
3. The settings get `marker_id`, `marker_etag` and the three findings.

On a server that ignores conditions, two devices pressing Create within
the same second can still both write a marker; the second one wins, and the
first device's first sync stops with "the marker was replaced" before it
deletes anything (section 12).

### Edit form

`verifyReplacementKey(accessKeyId, secret)` runs, at the stored location:
the listing, the marker check against `marker_id`
(`ConnectS3OtherVault` when it differs or is missing), and the probe. On
success Save writes the new secret, then the vault with the new
`access_key_id` and the three findings. A key whose bucket alias points at
another bucket (Garage keeps aliases per key) thus fails instead of
emptying the mirror. `fetchCurrentCertificate(storedSecret)` lists the
folder with the stored key so a changed certificate is offered again.

### Form

`S3VaultForm` (`views/s3_vault_form.dart`), registered as `s3VaultKind`,
label "S3-compatible storage" (translated), icon
`Icons.all_inbox_rounded` (`inventory_2` is the app's icon for a vault in
general, so it would not tell S3 apart), and a `notice` that shows the conditions line
of section 5 while any condition is not `honoured`. It reuses `ErrorLine`,
`FolderStatus` and `showTrustCertificateDialog` from
`remote_vault_form_parts.dart`.

- **Endpoint**: required URL field, hint
  `https://s3.eu-central-1.amazonaws.com`, helper "http:// is allowed for
  internal servers" (the existing text). Leaving the field preselects the
  addressing for that endpoint unless the user already chose one, and
  prefills the region when it is empty and the host names one.
- **Region**: required.
- **Addressing**: a dropdown, "Path style (endpoint/bucket)" or
  "Virtual-hosted style (bucket.endpoint)".
- **Bucket** and **Folder** (default `budget`).
- **Access key ID** and **Secret access key** (obscured), then Connect.
- **Where to find these**, expandable:
  - AWS: the regional endpoint, and an IAM key whose policy allows
    `s3:ListBucket` on the bucket with the condition `s3:prefix` =
    `<folder>/`, and `s3:GetObject`, `s3:PutObject` and `s3:DeleteObject`
    on `<bucket>/<folder>/*`.
  - Cloudflare R2: `https://<account id>.r2.cloudflarestorage.com`, region
    `auto`, and an R2 API token with Object Read & Write on the bucket.
  - Backblaze B2: `https://s3.<region>.backblazeb2.com`, and an
    application key limited to the bucket. B2 keeps every overwritten
    version until a lifecycle rule removes it.
  - Garage, SeaweedFS or MinIO: path style, and the region the server is
    set up with.
  - Never give the folder a lifecycle rule that expires objects: it deletes
    budget files on every device, and FlatPlan notices only once the
    marker file is gone (section 12).
- **Name** and **Create vault**, shown once connected.

Edit form: the name; the location read-only (the location line plus region
and addressing) with an S3 hint, "To use a different bucket or folder,
create a new vault."; "Key stored" with "Replace key" (both key fields and
Verify); and, for a pinned certificate, "Trust again".

## 7. Error handling

Nothing falls back silently. Sync errors show in the switcher status line
and the vault list, never in period editing.

| situation | behaviour |
|---|---|
| no network, timeout, 429, 500, 502, 503, 504 | Offline; dirty files wait; a timed-out request is aborted |
| unknown key, wrong secret | `S3KeyRejected`, needs attention: replace the key in the vault settings |
| key lost a permission | `S3AccessDenied` naming the operation and the object |
| bucket deleted | `S3BucketMissing`, never an empty folder |
| folder emptied, replaced, or another bucket behind the key | `S3FolderChanged`, never an empty folder |
| wrong region or a redirect | `S3WrongRegion` or `RemoteRedirected`, never followed |
| device clock more than 15 minutes off | `S3ClockSkewed`: set the clock |
| listing cut short, or an answer that is not the listing | `S3PartialListing` or `RemoteUnexpectedAnswer`, never a partial tree |
| a foreign object too large or not text | `S3ObjectTooLarge`, `S3ObjectNotText`, naming it |
| stale versions, either side | `RemoteConflict`, the engine's existing retry |
| a file deleted between listing and read | `SyncKeptChanging`, cleared by the next sync |
| certificate changed | `CertificateRejected`: trust it again in the vault settings |
| keychain unavailable, secret missing | the existing form and resolver behaviour |

## 8. Unit tests

All with fakes or loopback, no network.

- **Signer:** the three AWS suite vectors (canonical request, string to
  sign and signature each); the four S3 API Reference examples, two of
  them through `sign()`; the botocore S3 vectors; the `host` value with a
  default and a non-default port and an IPv6 literal; header value
  trimming; the encoder against `Uri.parse` round trips; `Uri.parse`
  dropping dot segments.
- **Loopback:** an `HttpServer` on 127.0.0.1 and a real `IOClient`: a
  listing, a PUT with `If-Match` and a body, and a DELETE are verified from
  the received headers, `Host` with its port included.
- **`S3Settings`:** round trip, the three findings (absent reads
  `ignored`), endpoint, folder and bucket rules, the default addressing,
  the region from the host, the virtual-hosted refusals, `requestHost` and
  keys in both styles, location line with and without folder.
- **`S3Api` against `MockClient` and `FakeS3`:** URLs in both styles; every
  request signed (`FakeS3` recomputes the signature with the signer and the
  known secret, so a changed byte fails); pagination over several pages
  with tokens that need encoding; a truncated page without a token, a
  repeated token, the page cap; each wrong listing shape (another root, a
  `ListAllMyBucketsResult`, an XHTML page, a wrong `Name`, a missing or
  different `Prefix`, `IsTruncated` missing or not a boolean, an entry
  without `Key`, `ETag` or `Size`, a key outside the prefix), each with its
  `S3AnswerFault` and value; ETags quoted either way and weak; UTF-8
  content; every row of the response mapping, with a 401
  `SignatureDoesNotMatch` and `RequestTimeTooSkewed` read before the
  catch-all 401; `NoSuchKey` as `S3NoSuchKey` on a read and a delete only;
  a 3xx is not followed; the timeout aborts the request (the abort trigger
  fires, a `FakeS3` that answers after the deadline has no effect, and an
  answer in time is not cut).
- **`S3RemoteStore` over `FakeS3`** (honouring, ignoring or refusing each
  condition as told, with unique ETags per write or MD5 ETags as real
  servers give):
  - `listTree` skips subfolders, dot names, `..` and names with `\`, and
    keeps the marker out of the result; `writeBatch` sends nothing for
    those names, the marker included
  - a missing marker, a replaced one, and one with a new ETag over the same
    content (accepted, read once)
  - a too-large object and a non-UTF-8 one throw their problems
  - the five stale cases, with nothing sent
  - non-`.yaml` puts, then `.yaml` puts, then deletes, whatever the batch
    order
  - 412, 409 and 404 `NoSuchKey` under a condition become `RemoteConflict`,
    and nothing after that write is sent
  - a 501 turns off only its own condition; a DELETE 501 leaves PUT
    conditions on
  - a put without an ETag returns no version for that name
  - a missing bucket, a refused key and a cut-short listing all throw; none
    returns `{}`
  - the engine's push and pull scenarios, a two-device race on an ignoring
    server that shows the documented gap and on an honouring server that
    shows none, and a half-done batch followed by an edit that leaves the
    conflict copy of section 5
- **Problems:** each new kind round-trips through `toJson` / `fromJson`,
  and a missing required field reads as `UnknownSyncProblem`; every new
  problem has a text in `syncProblemText` / `connectProblemText`, each
  answer fault a sentence of its own, and a quoted detail no doubled full
  stop.
- **`S3ConnectController`:** each missing and invalid field; the
  virtual-hosted refusals; the region prefill; happy path to the folder
  check with the other-files count; certificate offer, trust and success;
  key rejected (both reasons); the `http://` suggestion; wrong region;
  missing bucket; the folder outcomes; a changed connection field drops the
  connection, and a changed host drops the pin and the offer; the probe on
  an honouring, an ignoring and a refusing server, a read-only key, a key
  without delete (probe left, said so), a 403 on a condition only, a
  server that answers 412 to every `If-Match`, a probe object that
  "already exists", and the cleanup after a failure; Create making, or
  adopting, the marker and racing another device's on an honouring, an
  ignoring and a refusing server, and a 501 at Create; a prefilled region
  keeping its answer; a second Connect while one runs doing nothing; the
  replacement key flow, including a key that sees another bucket.
- **Widgets:** the kind chooser lists "S3-compatible storage"; Connect
  reveals the folder check, the conditions line, the name and Create;
  Create saves the secret before the vault with the marker and findings in
  its settings; the read-only key error keeps the form; the edit form's
  read-only location, Replace key (the new secret stored before the
  settings) and Trust again saving the new pin; the location line; the
  notice.
- **Registry:** `s3` is supported, and opening a vault opens no
  connection (counted through `HttpOverrides`).
- **Layout:** the S3 form, connected with every line showing, is a stop of
  `test/translated_layout_test.dart`.

## 9. Integration target

`tool/integration/run.sh` gains the targets `garage` and `seaweedfs`, and
`s3` for both. They are opt-in (not in the default run) and part of `all`.
Each starts in seconds. Ports are in the S3 range the handoff reserves:

| target | image | port | transport |
|---|---|---|---|
| `seaweedfs` | `chrislusf/seaweedfs:4.59` | 127.0.0.1:9443 | HTTPS with a certificate of its own for `s3.flatplan.invalid` (`.dart_tool/integration/tls-s3/`) |
| `garage` | `dxflrs/garage:v2.6.0` | 127.0.0.1:9444 (S3) and 9445 (admin, for the health check) | plain HTTP |

SeaweedFS does not share the git servers' certificate in `tls/`: a git run
makes a new one each time, which would change what S3 servers kept with
`--keep` present, and the reverse. `s3-servers.json` carries the S3
certificate's own fingerprint.

To keep the shared script's changes small and the other sessions' runs
safe:

- The S3 servers have their own compose file (`compose.s3.yaml`) and
  compose project (`flatplan-it-s3`). `compose down -v --remove-orphans`
  in either project can then never remove the other's containers.
- Their start, provisioning, readiness and stop live in
  `tool/integration/s3.sh`, which `run.sh` sources. `run.sh` itself gains
  the target names, a branch in its start, provision, test and stop steps
  for S3 targets, and filters in `write_servers_json`,
  `print_kept_servers` and the exit hint so that only git targets land in
  `servers.json`.
- Readiness is checked per server: Garage's admin health endpoint after
  its layout is applied (provisioning comes first), SeaweedFS's S3 port
  over HTTPS answering at all (an anonymous request gets 403, which counts
  as up).

Provisioning, per server: one bucket `flatplan`, a read-write key and a
read-only key on it. Garage through its CLI in the container (single-node
layout, `bucket create`, `key create`, `bucket allow`); SeaweedFS through
an identities file the script writes before starting it
(`.dart_tool/integration/seaweedfs-identities.json`: an admin identity, a
`Read:flatplan`/`List:flatplan`/`Write:flatplan` identity and a
`Read:flatplan`/`List:flatplan` one) and a bucket made by the admin.
Garage gets `root_domain = ".s3.garage.localhost"` for the virtual-hosted
test.

The connection details go to a separate file,
`.dart_tool/integration/s3-servers.json` (written under `umask 077`), named
by `FLATPLAN_INTEGRATION_S3`, so the existing `servers.json` schema and its
loader stay as they are. It also carries SeaweedFS's certificate
fingerprint. Each test works under a folder of its own (`t-<random>/…`), so
tests share the bucket without seeing each other.

The harness is run only as `flock /tmp/flatplan-it.lock
tool/integration/run.sh s3`, as the handoff requires. The separate compose
project limits the damage of a run that forgets the lock to the S3
servers.

Tests in `test/integration/`, tagged `integration`, in S3-only files
(`s3_*_test.dart`, `support/s3_servers.dart`):

- **Signer and listing on the wire:** every request of the suite goes
  through the real `IOClient` and the real servers, so a signature or
  encoding mismatch fails here first; a folder with a space and Cyrillic
  letters round-trips.
- **Store contract**, adapted from the git one: an empty folder lists
  empty; put, list and read round-trip, multi-byte content included, and
  returned versions equal listed ETags; a stale put and a stale delete made
  before the batch's listing raise `RemoteConflict` and leave the other
  writer's content on both servers; a listing of 120 files over pages of 50
  (`max-keys` set by a test-only page size) is complete; a missing bucket
  raises `S3BucketMissing`, an unknown key and a wrong secret
  `S3KeyRejected` with their reasons (on both servers, through Garage's
  messages there).
- **Conditions, measured:** each of the three conditions sent straight
  through `S3Api` with a stale value. The probe's verdict for each must
  match what the server did: honoured means 412 and the object unchanged,
  ignored means the write landed. No probe object is left behind.
- **Marker:** Create makes it; deleting it by hand stops the next sync
  with `S3FolderChanged`, and the mirror keeps its files.
- **Read-only key:** lists and reads; the probe reports it read-only; a
  write through the store raises `S3AccessDenied(write)`.
- **Certificate (SeaweedFS):** unpinned is offered the script's
  certificate, a wrong pin is refused, the right pin connects.
- **Virtual-hosted style (Garage):** the contract's round trip with
  `bucket.s3.garage.localhost:9444` as the request host. The test's
  `HttpClient` has a `connectionFactory` that connects to 127.0.0.1, so the
  test does not depend on how the machine resolves `*.localhost`.
- **Clock:** a signer whose clock is 20 minutes off gets `S3ClockSkewed`
  from SeaweedFS; Garage's acceptance is recorded.
- **Connect flow through the real controller:** connect shows the folder
  check before and after a push, and the conditions line on Garage only; a
  wrong secret gives the connect wording.
- **Engine end to end:** two devices on one folder; a push from one pulls
  into the other; concurrent edits keep the newest and a conflict copy.

Not in CI. AWS S3, Cloudflare R2 and Backblaze B2 need real accounts, which
this work does not create: they are listed in the PR as untested, R2's
DELETE condition and B2's conditions among them.

## 10. Documentation

- `AGENTS.md`: the `s3` provider and its files, the integration target.
- `doc/05_implementation_plan.md`: S3 as completed (7.4); candidates
  updated.
- `doc/01_storage_models.md`, `doc/02_architecture.md`: the kind where
  remote vaults are described, and the marker object.
- `README.md`: S3-compatible storage works.
- `PRIVACY.md`: an S3 vault sends period files only to the endpoint the
  user configured; the secret key stays in the platform keychain; the
  access key ID is stored in `vaults.json`; the folder holds a
  `.flatplan-vault` marker with a random id.
- `CHANGELOG.md` `[Unreleased]` → Added: the vault kind, and the
  integration targets for developers.
- `tool/integration/README.md`: the targets, their ports (9443, 9444) and
  images, that `all` now starts two more servers, and the lock.

## 11. File map

New:

```
lib/src/sync/s3/sigv4.dart
lib/src/sync/s3/s3_settings.dart
lib/src/sync/s3/s3_api.dart
lib/src/sync/s3/s3_remote_store.dart
lib/src/sync/s3/s3_provider.dart
lib/src/sync/s3/s3_marker.dart (the marker id and content)
lib/src/sync/s3/s3_probe.dart (S3WriteProbe and its outcomes)
lib/src/providers/s3_connect_controller.dart (+ .g.dart)
lib/src/views/s3_vault_form.dart
test/fixtures/s3/sigv4_botocore.json
test/sync/s3/fake_s3.dart
test/sync/s3/*_test.dart
test/s3_connect_controller_test.dart
test/s3_connect_texts_test.dart
test/s3_vault_form_test.dart
test/integration/s3_*_test.dart
test/integration/support/s3_servers.dart
tool/integration/compose.s3.yaml
tool/integration/garage.toml
tool/integration/s3.sh
tool/s3/sigv4_vectors.py
```

Changed, additively: `sync_problem.dart` (the `s3` provider and the new
problems), `connect_problem.dart`, `sync_texts.dart`, `connect_texts.dart`,
`open_vault_provider.dart` (registration), `vault_kinds.dart`,
`vault_list_view.dart` (a tooltip carrying a location line cut short: the
layout test found an S3 location line too long at 900×700),
`app_en.arb` and the generated `app_localizations*.dart`,
`tool/l10n/allowlist.txt` (the protocol words), `translated_layout_test.dart`
(five stops: the form, its help, the connected form, the edit form and
Replace key), `vault_form_view_test.dart` and `open_vault_provider_test.dart`
(the chooser and the registry), `test/helpers/unexpected_answer.dart` (the
`s3` case), `tool/integration/run.sh` and
`README.md`, `pubspec.yaml` and `pubspec.lock` (`xml` becomes direct), the
docs of section 10. No platform changes: macOS already has the network
entitlement.

Both this stream and WebDAV append to the end of `sync_problem.dart`'s
classes, its `_fromMap` switch, `syncProblemText` and the ARB file. Those
merges conflict textually; the resolution is to keep both blocks.

## 12. Known limits

- For a condition the server does not honour, the window of section 5.
- A half-done batch followed by a new edit leaves a conflict copy of the
  user's own earlier save (section 5).
- A folder whose marker is gone stops syncing; the only way on is a new
  vault, and unpushed changes in the old vault's mirror are not carried
  over. Restoring a folder from a mirror is a later feature.
- A server that is not strongly consistent can show old listings (section
  5).
- A key with characters XML cannot carry makes the listing an error.
- The three findings are refreshed only by Replace key; a runtime 501 is
  handled but not stored.
- Untested against AWS S3, Cloudflare R2 and Backblaze B2 for want of
  accounts; B2 does not document conditional writes and R2 does not
  document a conditional DELETE, so the probe decides.
- The marker tells an emptied folder apart only while the marker itself is
  gone. A lifecycle rule (or anyone with write access) that deletes period
  files and leaves the marker looks exactly like the user deleting them on
  another device: the next sync deletes them from every mirror. The form's
  help says never to set such a rule, and the marker-missing text names
  lifecycle rules, because a rule by age expires the marker, the oldest
  object, first.
- Create over a folder that holds files but no marker adopts those files
  as the vault's. The marker proves which vault the folder belongs to from
  then on, not where its earlier files came from; the folder check shows
  their count before Create.
- On a server that ignores `If-None-Match`, two devices pressing Create
  within the same moment can both write a marker. The later one wins, and
  the other device's first sync stops with "the marker was replaced"
  before it deletes anything (section 6).
- A request is aborted on this side at its deadline. A PUT the server
  received whole just before can still be stored after it; on a server
  that ignores conditions it could then land over a newer write. The window
  is the server's own processing time after the last byte, not the 30
  seconds.

## Appendix A. Measured server behaviour (2026-12-24)

Throwaway containers, requests signed by botocore 1.45.8, raw answers read.

| request | Garage v2.6.0 | SeaweedFS 4.59 |
|---|---|---|
| PUT `If-Match` wrong, existing key | 200, overwritten | 412 `PreconditionFailed` |
| PUT `If-Match` on a missing key | 200, created | 404 `NoSuchKey` |
| PUT `If-None-Match: *`, existing key | 200, overwritten | 412 |
| DELETE `If-Match` wrong, existing key | 204, deleted | 412 |
| DELETE `If-Match`, missing key | 204 | 412 |
| DELETE missing key, plain | 204 | 204 |
| same content written twice | same ETag (MD5) | same ETag (MD5) |
| listing ETag quoting | `&quot;…&quot;` | `&#34;…&#34;` |
| listing echoes `Name`, `Prefix` | yes | yes |
| folder marker object `budget/` | listed in `Contents` | listed in `Contents` |
| read-only key PUT / DELETE | 403 `AccessDenied` "Operation is not allowed for this key." | 403 `AccessDenied` |
| wrong secret | 403 `AccessDenied` "Forbidden: Invalid signature" | 403 `SignatureDoesNotMatch` |
| unknown key | 403 `AccessDenied` "Forbidden: No such key: GK…" | 403 `InvalidAccessKeyId` |
| wrong region | 400 `AuthorizationHeaderMalformed` with `<Region>` | accepted |
| clock 20 minutes off | accepted | 403 `RequestTimeTooSkewed` |
| missing bucket | 404 `NoSuchBucket` | 404 `NoSuchBucket` |
| `GET /?list-type=2…` on the endpoint | 200 `ListAllMyBucketsResult` | 200 `ListAllMyBucketsResult` |
| `encoding-type=url` | keys and prefix percent-encoded | ignored |
| virtual-hosted `flatplan.s3.garage.localhost` | works with `root_domain` | not set up |

## Appendix B. Review findings and how they were settled

A Fable reviewer read the first version of this design on 2026-12-24. Each
finding and what changed:

| # | finding | settled by |
|---|---|---|
| 1 | Any XML 200 read as an empty listing | the listing checks of section 3 |
| 2 | An emptied or replaced bucket wipes the mirrors | the marker (Decisions, sections 5 and 6) |
| 3 | DELETE conditions treated like PUT ones | three findings, per-condition fallback |
| 4 | The deadline did not abort the request | `AbortableRequest` |
| 5 | Unaddressable names, foreign objects | the name rule, the size and text problems, the other-files line |
| 6 | ETag edge cases | required in listings, `W/` stripped, optional on GET, assumptions stated |
| 7 | A half-done batch's conflict copy | stated in section 5; `.yaml` puts last; a test |
| 8 | The probe misjudged and left objects | the five-step probe with cleanup |
| 9 | Test gaps | loopback test, MD5 mode, per-condition measurement, vhost via `connectionFactory`, the S3 API Reference examples |
| 10 | Response mapping | Garage's messages, 401 needs an S3 code, 500 is busy, GET 404 is retryable, texts mention a proxy and the endpoint |
| 11 | Endpoint path prefix | refused |
| 12 | Pinning in virtual-hosted style | the pin follows the request host; unsuitable hosts refused |
| 13 | Plain HTTP | the wording above; the `http://` suggestion |
| 14 | `conditional_writes` lifecycle | absent reads `ignored`; shown before Create; limits stated |
| 15 | The harness | own compose project, `s3.sh`, per-server readiness, file names, `umask 077`, README |
| 16 | Form wording | S3 location hint, "Secret access key", region prefill, the policy and lifecycle help; partial listing needs attention |
| 17 | Eventual consistency understated | section 5 |
| 18 | Listing request shape, `encoding-type` | `/<bucket>?…`; no `encoding-type`, with the measured reason |
| 19 | Parallel merges | section 11; the `RemoteProvider` comment |
| 20 | Doc behind the code | this revision, appendix A |

## Appendix C. Branch review findings and how they were settled

A Fable reviewer read the whole branch on 2026-12-24, before the PR. Each
finding and what changed, all in the same PR:

| # | finding | settled by |
|---|---|---|
| 1 | Create wrote the marker on the strength of Connect's old listing, so on a server ignoring conditions it could replace another device's | `prepareCreate` lists again first and adopts a marker it finds (section 6); tests on honouring, ignoring and refusing servers |
| 2 | A region prefilled inside the run made the run drop its own answer | prefilled in `connect()` before the run; a test |
| 3 | `S3NoSuchKey` could leave a listing, `S3ConditionsNotImplemented` a Create or the probe | `NoSuchKey` read only on a read or a delete (section 3); a 501 at Create or in P5 handled |
| 4 | `writeBatch` would send a hidden name, the marker included | the filter of section 5, step 0 |
| 5 | Bucket names that move the request (`#`, `?`, `@`, `:`, `.`, `..`) | the bucket rule of section 4; `_` refused in virtual-hosted style |
| 6 | Lifecycle rules and a vault made over existing files not stated | section 12; the marker-missing and help texts |
| 7 | The probe took a 412 to a wrong ETag as proof of honouring | P3 and P5 also send the right ETag (section 6); P1's impossible 412 is a typed fault |
| 8 | "Aborted, so it cannot land later" overstated | the summary, the timeout row and section 12 |
| 9 | 401 read as "unknown key" before the signature and clock codes | the order of section 3; a test |
| 10 | SeaweedFS shared the git servers' certificate, which a git run replaces | its own `tls-s3` certificate and fingerprint (section 9) |
| 11 | Tests that could not fail or proved too little | the abort test checks an answer in time is not cut; the factory test counts real connections; the missing-bucket integration test names `S3BucketMissing`; Trust again and secret-first update tested on the S3 form; S3's place among the kinds pinned relative to GitHub, not by index |
| 12 | Enter in the secret field could start a second check | `connect` and `verifyReplacementKey` do nothing while busy |
| 13 | Wording: the region rule, a wrong region during Connect, English fragments in a detail, "key.)." | the region text; `ConnectS3WrongRegion`; `S3UnexpectedAnswer` with one sentence per fault; `inParentheses` |
| 14 | Docs behind the code | the icon, port 9445, `doc/05`, the plan's ticks and signatures |
