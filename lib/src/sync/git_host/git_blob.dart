import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Git's blob object id for [content]: SHA-1 of `"blob <len>\0" + bytes`.
/// Equal to the id a git host reports for a file (the `id` in GitLab's tree
/// listing, the `sha` in Gitea's and Forgejo's contents listing), so a push
/// can report the new version of a file without another request.
String gitBlobSha(String content) {
  final bytes = utf8.encode(content);
  final header = utf8.encode('blob ${bytes.length}\x00');
  return sha1.convert([...header, ...bytes]).toString();
}

/// The id of git's empty tree, the tree with no entries. A commit may name it
/// without anyone having created it first.
const gitEmptyTreeSha = '4b825dc642cb6eb9a060e54bf8d69288fbee4904';
