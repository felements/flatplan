import 'package:flatplan/src/sync/webdav/webdav_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String norm(String raw) => WebDavSettings.normalizeUrl(raw);

  WebDavSettings at(String url) => WebDavSettings(
    url: norm(url),
    username: 'alice',
    marker: '.flatplan-vault-0123456789abcdef',
  );

  group('normalizeUrl', () {
    test('defaults to https and ends with a slash', () {
      expect(
        norm('cloud.example.com/remote.php/dav/files/alice/Budget'),
        'https://cloud.example.com/remote.php/dav/files/alice/Budget/',
      );
      expect(norm('  https://nas.local:5006/dav/b/  '), 'https://nas.local:5006/dav/b/');
    });

    test('reads the dav and davs schemes of file managers', () {
      expect(norm('davs://nas.local/dav/b'), 'https://nas.local/dav/b/');
      expect(norm('dav://nas.local/dav/b'), 'http://nas.local/dav/b/');
      expect(norm('HTTP://nas.local/dav/b'), 'http://nas.local/dav/b/');
    });

    test('refuses other schemes and a missing host', () {
      expect(() => norm('ftp://x/y'), throwsFormatException);
      expect(() => norm('https://'), throwsFormatException);
      expect(() => norm('https:///Budget'), throwsFormatException);
      expect(() => norm(''), throwsFormatException);
      expect(() => norm('   '), throwsFormatException);
      // A `?` or `#` before the `@` would hide another host behind user
      // info that a URI parser reads as a query or a fragment.
      expect(() => norm('https://nas.local?x@evil.example/'), throwsFormatException);
      expect(() => norm('https://nas.local#@evil.example/'), throwsFormatException);
    });

    test('refuses a host no server can have, and a scheme without //', () {
      // A host is ASCII: Uri would percent-encode these into a name no
      // lookup finds, and the user would read "unreachable".
      expect(() => norm('https://bücher.example/x'), throwsFormatException);
      expect(() => norm('ho st/dav'), throwsFormatException);
      expect(() => norm('nas\t.local/dav'), throwsFormatException);
      expect(() => norm('https://nas.local:99999/dav'), throwsFormatException);
      expect(() => norm('https://nas.local:0/dav'), throwsFormatException);
      expect(() => norm('mailto:alice@nas.local'), throwsFormatException);
      expect(() => norm('webdav:nas.local/dav'), throwsFormatException);
    });

    test('reads a host and port without a scheme, and an IPv6 address', () {
      expect(norm('nas.local:8443/dav'), 'https://nas.local:8443/dav/');
      expect(norm('localhost:8080'), 'https://localhost:8080/');
      expect(norm('https://[::1]:8443/dav'), 'https://[::1]:8443/dav/');
      expect(norm('xn--bcher-kva.example/x'), 'https://xn--bcher-kva.example/x/');
    });

    test('drops a user name and password typed into the address', () {
      expect(norm('https://alice:secret@h/x'), 'https://h/x/');
      expect(norm('https://alice@h/x'), 'https://h/x/');
    });

    test('gives one address for a folder however it is typed', () {
      expect(norm('https://h/My Budget'), 'https://h/My%20Budget/');
      expect(norm('https://h/My%20Budget'), 'https://h/My%20Budget/');
      expect(norm('https://h//My%20Budget//'), 'https://h/My%20Budget/');
      expect(
        norm('https://h/%D0%91%D1%8E%D0%B4%D0%B6%D0%B5%D1%82'),
        norm('https://h/Бюджет'),
      );
      expect(
        norm('https://h/%d0%91%d1%8e%d0%b4%d0%b6%d0%b5%d1%82'),
        norm('https://h/Бюджет'),
      );
    });

    test('keeps # ? % and + as parts of a folder name', () {
      expect(norm('https://h/Budget #1'), 'https://h/Budget%20%231/');
      expect(norm('https://h/a?b'), 'https://h/a%3Fb/');
      expect(norm('https://h/50%'), 'https://h/50%25/');
      expect(norm('https://h/50%zz'), 'https://h/50%25zz/');
      expect(norm('https://h/a+b'), 'https://h/a%2Bb/');
    });

    test('refuses an escape that is not UTF-8, and dot segments', () {
      expect(() => norm('https://h/%ff'), throwsFormatException);
      expect(() => norm('https://h/a/../b'), throwsFormatException);
      expect(() => norm('https://h/./b'), throwsFormatException);
    });

    test('refuses a query or fragment marker in the server part', () {
      expect(() => norm('https://h?x/Budget'), throwsFormatException);
    });

    test('a bare server is its root folder', () {
      expect(norm('https://h'), 'https://h/');
      expect(norm('https://h/'), 'https://h/');
    });
  });

  group('file addresses', () {
    test('a file is one encoded segment below the folder', () {
      final settings = at('https://h/dav/Мой бюджет');

      expect(
        settings.fileUri('a b #?%+é.yaml').toString(),
        'https://h/dav/%D0%9C%D0%BE%D0%B9%20%D0%B1%D1%8E%D0%B4%D0%B6%D0%B5%D1%82/'
        'a%20b%20%23%3F%25%2B%C3%A9.yaml',
      );
      expect(
        settings.fileUri('a b #?%+é.yaml').pathSegments.last,
        'a b #?%+é.yaml',
      );
      expect(settings.folderUri.pathSegments, ['dav', 'Мой бюджет', '']);
    });

    test('the parent of a folder, and of the root', () {
      expect(WebDavSettings.parentUrl('https://h/dav/b/'), 'https://h/dav/');
      expect(WebDavSettings.parentUrl('https://h/dav/'), 'https://h/');
      expect(WebDavSettings.parentUrl('https://h/'), isNull);
    });
  });

  group('locationLine', () {
    test('leaves out a Nextcloud or ownCloud user root', () {
      expect(
        at('https://cloud.example.com/remote.php/dav/files/alice/Budget/2026').locationLine,
        'cloud.example.com · Budget/2026',
      );
      expect(
        at('https://cloud.example.com/remote.php/webdav/Budget').locationLine,
        'cloud.example.com · Budget',
      );
    });

    test('shows the whole path when nothing follows the user root', () {
      expect(
        at('https://cloud.example.com/remote.php/dav/files/alice').locationLine,
        'cloud.example.com · remote.php/dav/files/alice',
      );
    });

    test('decodes the path, and names a bare server alone', () {
      expect(at('https://h/dav/Мой%20бюджет').locationLine, 'h · dav/Мой бюджет');
      expect(at('https://h').locationLine, 'h');
    });

    test('the suggested name is the last folder, or the server', () {
      expect(at('https://h/dav/Мой%20бюджет').suggestedName, 'Мой бюджет');
      expect(at('https://h').suggestedName, 'h');
    });
  });

  group('the marker', () {
    test('is the prefix and 16 lowercase hex digits', () {
      expect(WebDavSettings.markerFor('0123456789abcdef'), '.flatplan-vault-0123456789abcdef');
      expect(WebDavSettings.isMarkerName('.flatplan-vault-0123456789abcdef'), isTrue);
      expect(WebDavSettings.isMarkerName('.flatplan-vault-0123456789ABCDEF'), isFalse);
      expect(WebDavSettings.isMarkerName('.flatplan-vault-0123'), isFalse);
      expect(WebDavSettings.isMarkerName('.flatplan-vault-0123456789abcdef.txt'), isFalse);
      expect(() => WebDavSettings.markerFor('xyz'), throwsArgumentError);
    });
  });

  group('the stored form', () {
    test('round-trips, leaving out an absent fingerprint', () {
      final settings = at('https://h/dav/b');
      final stored = settings.toSettings();

      expect(stored, {
        'url': 'https://h/dav/b/',
        'username': 'alice',
        'marker': '.flatplan-vault-0123456789abcdef',
      });
      final read = WebDavSettings.fromSettings(stored);
      expect(read.url, settings.url);
      expect(read.username, 'alice');
      expect(read.marker, settings.marker);
      expect(read.certFingerprint, isNull);
    });

    test('keeps a fingerprint and replaces fields by copyWith', () {
      final settings = at('https://h/dav/b').copyWith(certFingerprint: 'AB:CD');

      expect(settings.toSettings()['cert_fingerprint'], 'AB:CD');
      final changed = settings.copyWith(username: 'bob', marker: '.flatplan-vault-ffffffffffffffff');
      expect(changed.username, 'bob');
      expect(changed.marker, '.flatplan-vault-ffffffffffffffff');
      expect(changed.certFingerprint, 'AB:CD');
      expect(changed.url, settings.url);
      expect(WebDavSettings.fromSettings(changed.toSettings()).certFingerprint, 'AB:CD');
    });

    test('the host', () {
      expect(at('https://Cloud.Example.com:8443/dav').host, 'cloud.example.com');
    });
  });
}
