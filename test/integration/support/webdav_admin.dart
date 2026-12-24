import 'dart:convert';
import 'dart:math';

import 'package:flatplan/src/sync/git_host/pinned_client.dart';
import 'package:flatplan/src/sync/webdav/webdav_api.dart';
import 'package:flatplan/src/sync/webdav/webdav_remote_store.dart';
import 'package:flatplan/src/sync/webdav/webdav_settings.dart';

import 'servers.dart';

/// Acts on a WebDAV integration server as its user: makes a folder of its
/// own for each test, and changes files behind the store's back the way
/// another client would. Trusts only the run.sh certificate.
class WebDavAdmin {
  static final _random = Random();

  final IntegrationServer server;

  /// The run.sh certificate's, which [settingsFor] pins.
  final String fingerprint;
  final PinnedClient _pinned;
  final List<Uri> _folders = [];

  WebDavAdmin(this.server, this.fingerprint)
    : _pinned = buildPinnedClient(host: Uri.parse(server.baseUrl).host, certFingerprint: fingerprint);

  static String hex(int digits) => [for (var i = 0; i < digits; i++) _random.nextInt(16).toRadixString(16)].join();

  /// The user's WebDAV root, normalised.
  String get rootUrl => WebDavSettings.normalizeUrl(server.baseUrl);

  /// A pinned client for [username] and [password], the server's user by
  /// default. Shares this admin's connection, so [close] closes it too.
  WebDavApi api({String? username, String? password}) => WebDavApi(
    client: _pinned.client,
    username: username ?? server.username,
    password: password ?? server.password,
    takeRejectedCertificate: _pinned.takeRejected,
  );

  /// The address of a folder below the root that does not exist yet, named
  /// with a space and Cyrillic; [close] deletes it if a test made it.
  String newFolderUrl() {
    final url = WebDavSettings.normalizeUrl('$rootUrl${Uri.encodeComponent('it Мой бюджет ${hex(8)}')}');
    _folders.add(Uri.parse(url));
    return url;
  }

  /// A new folder of its own, holding a marker unless [withMarker] is false,
  /// and the settings a vault on it would store.
  Future<WebDavSettings> createFolder({bool withMarker = true}) async {
    final url = newFolderUrl();
    await api().mkcol(Uri.parse(url));
    final settings = settingsFor(url, marker: WebDavSettings.markerFor(hex(16)));
    if (withMarker) await putFile(settings, settings.marker, 'FlatPlan vault');
    return settings;
  }

  WebDavSettings settingsFor(String url, {String marker = ''}) =>
      WebDavSettings(url: url, username: server.username, marker: marker, certFingerprint: fingerprint);

  /// The store a vault on [settings] syncs through. Shares this admin's
  /// connection, so [close] closes it too.
  WebDavRemoteStore store(WebDavSettings settings) => WebDavRemoteStore(api: api(), settings: settings);

  /// Writes [name] in the folder without a precondition, as another client.
  Future<void> putFile(WebDavSettings settings, String name, String content) =>
      api().put(settings.fileUri(name), utf8.encode(content));

  Future<void> deleteFile(WebDavSettings settings, String name) => api().delete(settings.fileUri(name));

  Future<void> makeSubfolder(WebDavSettings settings, String name) =>
      api().mkcol(Uri.parse('${settings.url}${Uri.encodeComponent(name)}/'));

  /// Deletes the folders the tests made, then closes the connection.
  Future<void> close() async {
    for (final folder in _folders) {
      try {
        await api().delete(folder);
      } on Exception {
        // Never made, or already gone.
      }
    }
    _pinned.client.close();
  }
}
