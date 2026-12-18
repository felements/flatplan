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
    } on RemoteRequestFailed catch (e) {
      if (e.status != 404) rethrow;
      if (await api.branchExists(settings.owner, settings.repo, settings.branch)) {
        return const {}; // the folder does not exist yet
      }
      throw _branchMissing();
    }
    return {
      for (final e in entries)
        if (e.isFile) e.name: e.sha,
    };
  }

  /// The vault's repository, or a [RemoteRepositoryChanged] saying why it is
  /// not there any more.
  Future<RepoSummary> _checkedRepository() async {
    final RepoSummary repo;
    try {
      repo = await api.repo(settings.owner, settings.repo);
    } on RemoteRedirected {
      throw await _moved();
    } on RemoteRequestFailed catch (e) {
      if (e.status != 404) rethrow;
      throw _changed(RepositoryChange.missing);
    }
    if (repo.id != settings.repoId) throw _changed(RepositoryChange.replaced);
    return repo;
  }

  /// Names the repository's new path when the server still knows it by id.
  Future<RemoteRepositoryChanged> _moved() async {
    try {
      final moved = await api.repoById(settings.repoId);
      return _changed(RepositoryChange.renamed, newName: moved.fullName);
    } on Exception {
      return _changed(RepositoryChange.moved);
    }
  }

  RemoteRepositoryChanged _changed(RepositoryChange change, {String? newName}) => RemoteRepositoryChanged(
    provider: RemoteProvider.gitea,
    change: change,
    repository: settings.fullName,
    newName: newName,
  );

  RemoteBranchMissing _branchMissing() =>
      RemoteBranchMissing(branch: settings.branch, repository: settings.fullName);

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
    } on RemoteRequestFailed catch (e) {
      // The servers check every sha themselves and refuse the whole batch,
      // which covers a push that landed between the listing and the commit.
      final message = (e.detail ?? '').toLowerCase();
      if ((e.status == 409 || e.status == 422) && message.contains('sha does not match')) {
        throw RemoteConflict(changed);
      }
      if (e.status == 422 && message.contains('already exists')) throw RemoteConflict(created);
      if (e.status == 404 && message.contains('branch does not exist')) throw _branchMissing();
      if (e.status == 403) {
        throw RemotePushRefused(
          provider: RemoteProvider.gitea,
          branch: settings.branch,
          detail: e.detail ?? 'HTTP ${e.status}',
        );
      }
      rethrow;
    }
    return versions;
  }
}
