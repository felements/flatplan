import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  RemotePut put(String name, String? expected) => RemotePut(name: name, content: 'x', expectedVersion: expected);
  RemoteDelete delete(String name, String expected) => RemoteDelete(name: name, expectedVersion: expected);

  test('a change made from the listed version is not stale', () {
    expect(
      staleNames([put('a', 'v1'), delete('b', 'v2'), put('new', null)], {'a': 'v1', 'b': 'v2', 'other': 'v9'}),
      isEmpty,
    );
  });

  test('an update of a file that moved on, or is gone, is stale', () {
    expect(staleNames([put('a', 'v1'), put('b', 'v1')], {'a': 'v2'}), ['a', 'b']);
  });

  test('a new file whose name is taken is stale', () {
    expect(staleNames([put('a', null)], {'a': 'v1'}), ['a']);
  });

  test('a delete of a file that moved on, or is gone, is stale', () {
    expect(staleNames([delete('a', 'v1'), delete('b', 'v1')], {'a': 'v2'}), ['a', 'b']);
  });

  test('stale names come in the order of the batch', () {
    expect(staleNames([put('c', 'v0'), put('b', 'v1'), put('a', 'v0')], {'a': 'v1', 'b': 'v1', 'c': 'v1'}), ['c', 'a']);
  });
}
