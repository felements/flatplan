import 'package:http/http.dart' as http;

import '../http/bounded_exchange.dart';
import '../remote_store.dart';

/// The most an answer of a git host may hold: 160 MiB.
///
/// The largest a host legitimately sends is a file. GitHub's blob API serves
/// files up to 100 MB and gitlab.com takes files up to 100 MiB; as base64
/// with a line break every 60 characters, each two bytes in JSON, 100 MiB
/// make 137.8 MiB. Next is a listing without pages: Gitea answers a whole
/// folder at once with some 1.5 KB for each file, so the limit holds a
/// folder of about 100,000 files.
///
/// It is far above any budget file on purpose. The git stores put no limit
/// on a file, so a folder that also holds a large text file syncs, and has
/// to go on doing so.
const gitHostMaxAnswerBytes = 160 * 1024 * 1024;

/// Adds up the pages of one listing, so that a host which never stops
/// naming a next page ends in an error, not in a listing cut short: a file
/// missing from a listing reads as deleted.
class ListingSize {
  final RemoteProvider provider;
  final int limit;
  int _bytes = 0;

  ListingSize(this.provider, this.limit);

  void add(http.Response page) {
    _bytes += page.bodyBytes.length;
    if (_bytes > limit) throw unexpectedlyLarge(provider, limit);
  }
}
