import '../git_host/git_blob.dart';
import '../remote_store.dart';
import 'github_api.dart';
import 'github_settings.dart';

/// What [GitHubRemoteStore] read before a push: the vault folder's files at
/// [head], the commit a push builds on. [head] is null for an empty
/// repository.
class _Snapshot {
  final bool archived;
  final String? head;
  final Map<String, String> files;

  const _Snapshot({required this.archived, required this.head, required this.files});
}

/// A vault folder in a repository on github.com. Versions are git blob ids,
/// so identical content is never a conflict and a push can report new
/// versions without another request.
///
/// A push builds a tree on the head it listed, commits it, and moves the
/// branch with `force: false`: GitHub refuses the move when someone else
/// pushed in between, so the race ends in [RemoteConflict], never in a lost
/// change. Every push is one commit, except the first into an empty
/// repository (see [writeBatch]).
class GitHubRemoteStore implements RemoteStore {
  static const commitMessagePrefix = 'FlatPlan sync';

  final GitHubApi api;
  final GitHubSettings settings;

  GitHubRemoteStore({required this.api, required this.settings});

  static String commitMessage(int count) => '$commitMessagePrefix: $count ${count == 1 ? 'file' : 'files'}';

  @override
  Future<Map<String, String>> listTree() async => (await _snapshot()).files;

  /// Checks the repository is still the one the vault was created with
  /// before listing: the engine deletes mirror files it no longer sees, so a
  /// renamed, recreated or missing repository, a missing branch or a
  /// truncated listing must be an error and never an empty tree.
  Future<_Snapshot> _snapshot() async {
    final repo = await _checkedRepository();

    final String? head;
    try {
      head = await api.head(settings.owner, settings.repo, settings.branch);
    } on GitHubApiException catch (e) {
      if (e.status != 404) rethrow;
      // Not empty (that answers 409), so the branch is really missing.
      throw GitHubApiException(404, _branchMissing);
    }
    // Safe to read as empty: the repository was just proven to be the vault's.
    if (head == null) return _Snapshot(archived: repo.archived, head: null, files: const {});

    final FolderTree tree;
    try {
      tree = await api.folderTree(settings.owner, settings.repo, head, settings.folder);
    } on GitHubApiException catch (e) {
      if (e.status != 404) rethrow; // 422, a file where the folder should be, is already named
      // The commit was just read, so the folder does not exist yet. GitHub
      // also answers 404 for any path of a commit whose tree is empty.
      return _Snapshot(archived: repo.archived, head: head, files: const {});
    }
    if (tree.truncated) throw _partialListing(settings.folder.isEmpty ? settings.fullName : settings.folder);
    return _Snapshot(
      archived: repo.archived,
      head: head,
      files: {
        for (final e in tree.entries)
          if (e.isFile) e.name: e.sha,
      },
    );
  }

  /// The vault's repository, or a [RepositoryChanged] saying why it is not
  /// there any more. Redirects are never followed.
  Future<GitHubRepo> _checkedRepository() async {
    final GitHubRepo repo;
    try {
      repo = await api.repo(settings.owner, settings.repo);
    } on RepositoryMoved {
      throw RepositoryChanged(301, await _movedMessage());
    } on GitHubApiException catch (e) {
      if (e.status != 404) rethrow;
      // GitHub answers 404 both for a missing repository and for one the
      // token was not given.
      throw RepositoryChanged(
        404,
        'Repository ${settings.fullName} was not found, or the token cannot see it. '
        'It may have been renamed or deleted.',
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

  /// Names the repository's new path when GitHub still knows it by id.
  Future<String> _movedMessage() async {
    try {
      final moved = await api.repoById(settings.repoId);
      return '${settings.fullName} was renamed to ${moved.fullName}. Create a new vault for it.';
    } on Exception {
      return '${settings.fullName} has moved. Create a new vault for it.';
    }
  }

  /// GitHub answered 200 but left entries out of a listing of [listed] (the
  /// folder, or the whole repository): they would look deleted.
  GitHubApiException _partialListing(String listed) =>
      GitHubApiException(200, "GitHub listed '$listed' only in part, so FlatPlan will not sync it.");

  String get _branchMissing => "Branch '${settings.branch}' was not found in ${settings.fullName}.";

  @override
  Future<RemoteFile> read(String name) async {
    final file = await api.readFile(settings.owner, settings.repo, settings.branch, settings.pathOf(name));
    return RemoteFile(content: file.content, version: file.sha);
  }

  @override
  Future<Map<String, String>> writeBatch(List<RemoteChange> changes) async {
    // The full snapshot, identity check included, so a push never reaches a
    // renamed or recreated repository either.
    final snapshot = await _snapshot();
    if (snapshot.archived) {
      // GitHub answers every write to an archived repository with 404, which
      // would otherwise read as a lost repository.
      throw RepositoryArchived(403, '${settings.fullName} is archived on GitHub, so nothing can be pushed to it.');
    }

    final current = snapshot.files;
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
    final pending = <RemoteChange>[];
    for (final change in changes) {
      if (change case RemotePut(:final name, :final content, :final expectedVersion)) {
        final sha = gitBlobSha(content);
        versions[name] = sha;
        if (sha == expectedVersion) continue; // already on the remote
      }
      pending.add(change);
    }
    // A commit with nothing in it would still be a commit.
    if (pending.isEmpty) return versions;

    final batch = [for (final c in changes) c.name];
    final head = snapshot.head;
    if (head == null) {
      await _firstFile(pending, batch);
      return versions;
    }

    // GitHub answers 404 to a tree with no entries, so a push that deletes
    // the last files of the repository commits git's empty tree instead.
    final emptiesRepository = await _deletesEveryFile(pending, current, head);
    try {
      final String tree;
      if (emptiesRepository) {
        tree = gitEmptyTreeSha;
      } else {
        tree = await api.createTree(settings.owner, settings.repo, head, [
          for (final change in pending)
            switch (change) {
              RemotePut(:final name, :final content) => TreeChange.put(settings.pathOf(name), content),
              RemoteDelete(:final name) => TreeChange.delete(settings.pathOf(name)),
            },
        ]);
      }
      final commit = await api.createCommit(settings.owner, settings.repo, commitMessage(pending.length), tree, head);
      await api.moveBranch(settings.owner, settings.repo, settings.branch, commit);
    } on GitHubApiException catch (e) {
      final message = e.message.toLowerCase();
      // The head moved after the snapshot. The tree and commit just made stay
      // unreferenced and invisible; the engine pulls and rebuilds the batch.
      if (e.status == 422 && message.contains('not a fast forward')) throw RemoteConflict(batch);
      if (e.status == 422 && message.contains('reference does not exist')) {
        throw GitHubApiException(404, _branchMissing);
      }
      if (_refusal(e) case final refused?) throw refused;
      rethrow;
    }
    return versions;
  }

  /// Whether [pending] leaves the repository with no file at all at [head]:
  /// only deletes, of every file of the folder listing [current], and nothing
  /// else in the whole tree of [head] (a file elsewhere, a symlink, a
  /// submodule) outlives them. Only then is the full tree read, and a listing
  /// GitHub cut short is an error, never a guess.
  Future<bool> _deletesEveryFile(List<RemoteChange> pending, Map<String, String> current, String head) async {
    final deleted = {for (final change in pending.whereType<RemoteDelete>()) change.name};
    if (deleted.length != pending.length || !current.keys.every(deleted.contains)) return false;

    final tree = await api.fullTree(settings.owner, settings.repo, head);
    // The whole repository was listed, not the folder.
    if (tree.truncated) throw _partialListing(settings.fullName);
    final paths = {for (final name in deleted) settings.pathOf(name)};
    return tree.entries.every((e) => e.type == 'tree' || paths.contains(e.name));
  }

  /// The first push into an empty repository. GitHub refuses git objects
  /// there, so the first of [pending] by name goes through the contents API,
  /// which creates the branch. The stale check left only creates: in an
  /// empty snapshot every update and delete is stale.
  ///
  /// When more remain, this stops with a [RemoteConflict] for them instead of
  /// building them on the new commit: another device may have initialised
  /// the repository in between, and the rest was only checked against an
  /// empty listing. The engine's retry pulls, finds the landed file equal to
  /// its dirty copy, and sends the rest through the checked path.
  Future<void> _firstFile(List<RemoteChange> pending, List<String> batch) async {
    final puts = pending.cast<RemotePut>().toList()..sort((a, b) => a.name.compareTo(b.name));
    final first = puts.first;
    try {
      await api.createFile(
        settings.owner,
        settings.repo,
        settings.branch,
        settings.pathOf(first.name),
        commitMessage(1),
        first.content,
      );
    } on GitHubApiException catch (e) {
      // A protected branch is also a 422, and says so: that is a refusal.
      if (_refusal(e) case final refused?) throw refused;
      // Any other 422: the file is there after all, another device pushed first.
      if (e.status == 422) throw RemoteConflict(batch);
      rethrow;
    }
    if (puts.length > 1) throw RemoteConflict([for (final p in puts.skip(1)) p.name]);
  }

  /// The push-refused error for a write GitHub would not take from this
  /// token (403), or to a protected branch; null for anything else.
  GitHubApiException? _refusal(GitHubApiException e) {
    if (e.status != 403 && !(e.status == 422 && e.message.toLowerCase().contains('protected'))) {
      return null;
    }
    // GitHub's messages may end in a full stop, and the sentence goes on.
    final reason = e.message.endsWith('.') ? e.message.substring(0, e.message.length - 1) : e.message;
    return GitHubApiException(
      403,
      "GitHub refused the push to '${settings.branch}': $reason. "
      'Check that the token has Contents: Read and write and the branch is not protected.',
    );
  }
}
