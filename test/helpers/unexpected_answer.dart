import 'package:flatplan/src/components/connect_texts.dart';
import 'package:flatplan/src/components/sync_texts.dart';
import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'localized_app.dart';

/// What the English sentence of an unexpected answer of [provider] starts
/// with; the detail the parser reported follows.
String unexpectedAnswerPrefix(RemoteProvider provider) => switch (provider) {
  RemoteProvider.gitlab => 'Unexpected answer from GitLab: ',
  RemoteProvider.github => 'Unexpected answer from GitHub: ',
  RemoteProvider.gitea => 'Unexpected answer from the server: ',
  RemoteProvider.s3 => 'Unexpected answer from the server: ',
  RemoteProvider.webdav => 'Unexpected answer from the server: ',
};

/// A [RemoteUnexpectedAnswer] of [provider].
///
/// It carries what the parser reported. That is not asserted word for word
/// (the Dart SDK words it as it likes); it is only not empty, and the
/// sentence is the provider's prefix plus it.
Matcher throwsUnexpectedAnswer(RemoteProvider provider) => throwsA(
  isA<RemoteUnexpectedAnswer>()
      .having((e) => e.provider, 'provider', provider)
      .having((e) => e.detail, 'detail', isNotEmpty)
      .having(
        (e) =>
            syncProblemText(enL10n, e) ==
            '${unexpectedAnswerPrefix(provider)}${e.detail}',
        'sentence is the prefix and the detail',
        isTrue,
      ),
);

/// Expects [problem] (a wizard's `connectError`, or the problem of a folder
/// check) to be [provider]'s unexpected answer, read as in
/// [throwsUnexpectedAnswer].
void expectUnexpectedAnswer(ConnectProblem? problem, RemoteProvider provider) {
  expect(problem, isA<ConnectRemoteFailed>());
  final answer = (problem! as ConnectRemoteFailed).problem;
  expect(answer, isA<RemoteUnexpectedAnswer>());
  final detail = (answer as RemoteUnexpectedAnswer).detail;
  expect(answer.provider, provider);
  expect(detail, isNotEmpty);
  expect(
    connectProblemText(enL10n, problem),
    '${unexpectedAnswerPrefix(provider)}$detail',
  );
}
