import '../sync/sync_problem.dart';

/// Why a connect wizard cannot go on, as a typed value. The three wizard
/// controllers set these as their `connectError` and `FolderCheck.error`; the
/// forms name them in the language of the app (`connectProblemText`), so a
/// controller never builds a sentence.
///
/// What a server or the system said (an address, a version, a server's own
/// message) travels untranslated as a field; the view puts it into the
/// translated sentence.
sealed class ConnectProblem {
  const ConnectProblem();
}

/// The server address field is empty.
final class ConnectAddressMissing extends ConnectProblem {
  const ConnectAddressMissing();
}

/// The token field is empty.
final class ConnectTokenMissing extends ConnectProblem {
  const ConnectTokenMissing();
}

/// The server refused the token (HTTP 401) while the wizard was using it.
final class ConnectTokenRejected extends ConnectProblem {
  final RemoteProvider provider;

  const ConnectTokenRejected(this.provider);
}

/// The token reads the repository, but the account may not push to it.
final class ConnectCannotPush extends ConnectProblem {
  const ConnectCannotPush();
}

/// The repository is archived: readable, never writable.
final class ConnectRepositoryArchived extends ConnectProblem {
  const ConnectRepositoryArchived();
}

/// The write probe showed that the token may only read.
final class ConnectTokenReadOnly extends ConnectProblem {
  final RemoteProvider provider;

  const ConnectTokenReadOnly(this.provider);
}

/// A GitHub classic token without the `repo` scope, which lists no private
/// repository.
final class ConnectClassicTokenWithoutRepo extends ConnectProblem {
  const ConnectClassicTokenWithoutRepo();
}

/// A GitLab legacy token without the `api` scope.
final class ConnectLegacyTokenWithoutApi extends ConnectProblem {
  const ConnectLegacyTokenWithoutApi();
}

/// The address answers, but not with a Gitea or Forgejo API.
final class ConnectNoGiteaApi extends ConnectProblem {
  final String address;

  const ConnectNoGiteaApi(this.address);
}

/// The address redirects to another one, which is the one to type.
final class ConnectServerRedirects extends ConnectProblem {
  /// The server's address, without the endpoint that was asked for.
  final String server;

  const ConnectServerRedirects(this.server);
}

/// A Gitea or Forgejo server older than the first release the multi-file
/// commit endpoint exists in.
final class ConnectServerTooOld extends ConnectProblem {
  /// What the server reported, untranslated.
  final String version;

  /// The `N` of the oldest supported `1.N` release.
  final int minimumMinor;

  const ConnectServerTooOld(this.version, this.minimumMinor);
}

/// A sync problem met while the wizard talked to the server, named as the
/// sync status names it: an unreachable server, a server's own message, a
/// repository that was replaced or is missing, a branch that is gone, a
/// listing GitHub cut short.
final class ConnectRemoteFailed extends ConnectProblem {
  final SyncProblem problem;

  const ConnectRemoteFailed(this.problem);
}

/// Anything the wizard has no problem of its own for: an exception from a
/// plugin or the platform. [detail] is its own text.
final class ConnectUnexpected extends ConnectProblem {
  final String detail;

  const ConnectUnexpected(this.detail);
}

/// The line under GitHub's repository field: how to reach a public
/// repository, or why the list of private ones is empty.
///
/// It is not a problem, but it lives here for the same reason the problems
/// do: the controller reports what it found as a typed value, and
/// `gitHubListHintText` names it in the app language, so the controller never
/// builds a sentence.
enum GitHubListHint { publicRepository, noPrivateRepositories }
