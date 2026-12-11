import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_opener.g.dart';

/// Opens [url] outside the app, in the user's browser. Resolves to whether
/// anything handled it.
typedef LinkOpener = Future<bool> Function(Uri url);

/// How the app opens a web address. Widget tests override this to capture the
/// address instead of launching a browser.
@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) =>
    (url) => launchUrl(url, mode: LaunchMode.externalApplication);
