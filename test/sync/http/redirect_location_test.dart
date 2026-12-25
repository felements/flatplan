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
}
