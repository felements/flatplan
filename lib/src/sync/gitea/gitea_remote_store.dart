import '../git_host/git_blob.dart';
import '../remote_store.dart';
import 'gitea_api.dart';
import 'gitea_settings.dart';

/// A vault folder in a Gitea or Forgejo repository. Versions are git blob
/// ids, so identical content is never a conflict and a push can report new
/// versions without another request. Every push is one commit.
class GiteaRemoteStore implements RemoteStore {
  static const commitMessagePrefix = 'FlatPlan sync';

  final GiteaApi api;
  final GiteaSettings settings;

  GiteaRemoteStore({required this.api, required this.settings});

  static String commitMessage(int count) =>
      '$commitMessagePrefix: $count ${count == 1 ? 'file' : 'files'}';

  /// Checks the repository is still the one the vault was created with
  /// before listing: the engine deletes mirror files it no longer sees, so
  /// a renamed, recreated or missing repository, or a missing branch, must
  /// be an error and never an empty tree.
  @override
  Future<Map<String, String>> listTree() async {
    final repo = await _checkedRepository();
    if (repo.empty) return const {};

    final List<ContentEntry> entries;
    try {
      entries = await api.list(settings.owner, settings.repo, settings.branch, settings.folder);
    } on GiteaApiException catch (e) {
      if (e.status != 404) rethrow;
      if (await api.branchExists(settings.owner, settings.repo, settings.branch)) {
        return const {}; // the folder does not exist yet
      }
      throw GiteaApiException(404, _branchMissing);
    }
    return {
      for (final e in entries)
        if (e.isFile) e.name: e.sha,
    };
  }

  /// The vault's repository, or a [RepositoryChanged] saying why it is not
  /// there any more.
  Future<RepoSummary> _checkedRepository() async {
    final RepoSummary repo;
    try {
      repo = await api.repo(settings.owner, settings.repo);
    } on RepositoryMoved {
      throw RepositoryChanged(301, await _movedMessage());
    } on GiteaApiException catch (e) {
      if (e.status != 404) rethrow;
      throw RepositoryChanged(
        404,
        'Repository ${settings.fullName} was not found. It may have been renamed or deleted.',
      );
    }
    if (repo.id != settings.repoId) {
      throw RepositoryChanged(
        409,
        '${settings.fullName} is no longer the repository this vault was created with. '
        'Create a new vault.',
      );
    }
    return repo;
  }

  /// Names the repository's new path when the server still knows it by id.
  Future<String> _movedMessage() async {
    try {
      final moved = await api.repoById(settings.repoId);
      return '${settings.fullName} was renamed to ${moved.fullName}. Create a new vault for it.';
    } on Exception {
      return '${settings.fullName} has moved. Create a new vault for it.';
    }
  }

  String get _branchMissing => "Branch '${settings.branch}' was not found in ${settings.fullName}.";

  @override
  Future<RemoteFile> read(String name) async {
    final file = await api.readFile(settings.owner, settings.repo, settings.branch, settings.pathOf(name));
    return RemoteFile(content: file.content, version: file.sha);
  }

  @override
  Future<Map<String, String>> writeBatch(List<RemoteChange> changes) async {
    // The full listing, identity check included, so a push never reaches a
    // renamed or recreated repository either.
    final current = await listTree();

    final stale = <String>[];
    for (final change in changes) {
      final live = current[change.name];
      switch (change) {
        case RemotePut(:final expectedVersion):
          if (expectedVersion == null ? live != null : live != expectedVersion) {
            stale.add(change.name);
          }
        case RemoteDelete(:final expectedVersion):
          if (live != expectedVersion) stale.add(change.name);
      }
    }
    if (stale.isNotEmpty) throw RemoteConflict(stale);

    final versions = <String, String>{};
    final files = <FileChange>[];
    final created = <String>[];
    final changed = <String>[];
    for (final change in changes) {
      switch (change) {
        case RemotePut(:final name, :final content, :final expectedVersion):
          final sha = gitBlobSha(content);
          versions[name] = sha;
          if (sha == expectedVersion) continue; // already on the remote
          if (expectedVersion == null) {
            created.add(name);
            files.add(FileChange(operation: 'create', path: settings.pathOf(name), content: content));
          } else {
            changed.add(name);
            files.add(FileChange(
              operation: 'update',
              path: settings.pathOf(name),
              content: content,
              sha: expectedVersion,
            ));
          }
        case RemoteDelete(:final name, :final expectedVersion):
          changed.add(name);
          files.add(FileChange(operation: 'delete', path: settings.pathOf(name), sha: expectedVersion));
      }
    }
    // Both servers turn an empty `files` list into an empty commit.
    if (files.isEmpty) return versions;

    try {
      await api.changeFiles(
        settings.owner,
        settings.repo,
        settings.branch,
        commitMessage(files.length),
        files,
      );
    } on GiteaApiException catch (e) {
      // The servers check every sha themselves and refuse the whole batch,
      // which covers a push that landed between the listing and the commit.
      final message = e.message.toLowerCase();
      if ((e.status == 409 || e.status == 422) && message.contains('sha does not match')) {
        throw RemoteConflict(changed);
      }
      if (e.status == 422 && message.contains('already exists')) throw RemoteConflict(created);
      if (e.status == 404 && message.contains('branch does not exist')) {
        throw GiteaApiException(404, _branchMissing);
      }
      if (e.status == 403) {
        throw GiteaApiException(
          403,
          "The server refused the push to '${settings.branch}': ${e.message}. "
          'Check that the token has write:repository and the branch is not protected.',
        );
      }
      rethrow;
    }
    return versions;
  }
}
