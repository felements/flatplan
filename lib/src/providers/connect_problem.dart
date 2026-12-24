import '../sync/s3/s3_settings.dart';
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

/// A field of the S3 connect form, as a problem names it.
enum S3Field { endpoint, region, bucket, folder, accessKeyId, secretAccessKey }

/// A required field of the S3 form is empty.
final class ConnectS3FieldMissing extends ConnectProblem {
  final S3Field field;

  const ConnectS3FieldMissing(this.field);
}

/// A field of the S3 form holds what no request can carry: an endpoint
/// with a path, a bucket with a `/` or a space, a folder with a `.` or
/// `..` segment, a region or key ID with a space or `/`.
final class ConnectS3FieldInvalid extends ConnectProblem {
  final S3Field field;

  const ConnectS3FieldInvalid(this.field);
}

/// Virtual-hosted style cannot address this bucket at this endpoint.
final class ConnectS3VirtualHostUnsuitable extends ConnectProblem {
  final S3VirtualHostProblem reason;

  const ConnectS3VirtualHostUnsuitable(this.reason);
}

/// The server refused the typed key: the connect form's wording of
/// [S3KeyRejected], which asks to check the key rather than replace it in
/// the vault settings.
final class ConnectS3KeyRejected extends ConnectProblem {
  final S3KeyRejection reason;
  final String accessKeyId;

  const ConnectS3KeyRejected(this.reason, this.accessKeyId);
}

/// A TLS failure at an endpoint typed without a scheme, where `https://`
/// was assumed: the server may speak plain http.
final class ConnectS3TlsTryHttp extends ConnectProblem {
  final String host;

  /// The TLS message, untranslated.
  final String detail;

  const ConnectS3TlsTryHttp(this.host, this.detail);
}

/// The write test showed that the key may list the folder but not write
/// to it.
final class ConnectS3KeyReadOnly extends ConnectProblem {
  /// The server's own message, when it sent one.
  final String? detail;

  const ConnectS3KeyReadOnly([this.detail]);
}

/// The write test could write but not delete; its object stays in the
/// folder, hidden from sync by the dot its name starts with.
final class ConnectS3KeyCannotDelete extends ConnectProblem {
  /// The server's own message, when it sent one.
  final String? detail;

  const ConnectS3KeyCannotDelete([this.detail]);
}

/// The folder holds a `.flatplan-vault` object FlatPlan did not write.
final class ConnectS3MarkerUnreadable extends ConnectProblem {
  /// The start of what the object holds, untranslated.
  final String detail;

  const ConnectS3MarkerUnreadable(this.detail);
}

/// A replacement key sees another vault's marker, or none, at the stored
/// bucket and folder: it reaches another bucket than the vault's.
final class ConnectS3OtherVault extends ConnectProblem {
  const ConnectS3OtherVault();
}

/// The create form's bucket is in another region than the one typed;
/// [region] is the one the server named, when it named one. Unlike the
/// sync problem, the form can still take another region.
final class ConnectS3WrongRegion extends ConnectProblem {
  final String bucket;
  final String? region;

  const ConnectS3WrongRegion(this.bucket, [this.region]);
}

/// The line under GitHub's repository field: how to reach a public
/// repository, or why the list of private ones is empty.
///
/// It is not a problem, but it lives here for the same reason the problems
/// do: the controller reports what it found as a typed value, and
/// `gitHubListHintText` names it in the app language, so the controller never
/// builds a sentence.
enum GitHubListHint { publicRepository, noPrivateRepositories }
