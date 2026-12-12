import 'package:http/http.dart' as http;

import '../../models/models.dart';
import '../remote_store.dart';
import 'github_api.dart';
import 'github_remote_store.dart';
import 'github_settings.dart';

/// The API client production code uses for a vault. github.com has a
/// publicly trusted certificate, so there is no pin: a plain client and the
/// system trust store. Tests pass [client] to skip the real network.
GitHubApi gitHubApiFor({required String token, http.Client? client}) =>
    GitHubApi(client: client ?? http.Client(), token: token);

/// Builds a [GitHubRemoteStore] for a vault. Makes no request: a bad token
/// or a changed repository surfaces at the first sync, so opening works
/// offline.
Future<RemoteStore> gitHubStoreFactory(RemoteVaultLocation location, Map<String, String> secrets) async {
  final settings = GitHubSettings.fromSettings(location.settings);
  final token = secrets[GitHubSettings.secretName];
  if (token == null) {
    throw StateError('The GitHub vault has no token in secure storage.');
  }
  return GitHubRemoteStore(
    api: gitHubApiFor(token: token),
    settings: settings,
  );
}

void registerGitHubProvider(RemoteStoreRegistry registry) => registry.register(GitHubSettings.kind, gitHubStoreFactory);
