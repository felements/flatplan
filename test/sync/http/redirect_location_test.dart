import 'package:flatplan/src/sync/http/redirect_location.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final request = Uri.parse('https://files.example.org/dav/budget/a.yaml');

  test('an absolute address stays as sent', () {
    expect(resolveLocation(request, 'https://other.example.org/x'), 'https://other.example.org/x');
  });

  test('a relative one is resolved against the request', () {
    expect(resolveLocation(request, '/login?next=1'), 'https://files.example.org/login?next=1');
    expect(resolveLocation(request, 'b.yaml'), 'https://files.example.org/dav/budget/b.yaml');
  });

  test('one that is no address is kept rather than thrown', () {
    expect(resolveLocation(request, 'http://[broken'), 'http://[broken');
  });

  test('no header, no address', () {
    expect(resolveLocation(request, null), isNull);
  });

  group('the same origin is the same scheme, host and port:', () {
    final origin = Uri.parse('https://git.example.org/api');
    bool same(String other) => isSameOrigin(origin, Uri.parse(other));

    test('whatever the path, the query and the case of the host', () {
      expect(same('https://git.example.org/other?x=1#y'), isTrue);
      expect(same('HTTPS://GIT.example.org/'), isTrue);
    });

    test('with the default port written out', () {
      expect(same('https://git.example.org:443/'), isTrue);
    });

    test('another scheme', () {
      expect(same('http://git.example.org/'), isFalse);
      expect(same('http://git.example.org:443/'), isFalse);
      expect(same('ftp://git.example.org:443/'), isFalse);
    });

    test('another port', () {
      expect(same('https://git.example.org:8443/'), isFalse);
    });

    test('another host, however alike it looks', () {
      expect(same('https://example.org/'), isFalse);
      expect(same('https://git.example.org.evil.test/'), isFalse);
      expect(same('https://git.example.org@evil.test/'), isFalse);
      expect(same('https://sub.git.example.org/'), isFalse);
    });
  });
}
