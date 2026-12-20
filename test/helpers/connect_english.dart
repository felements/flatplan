import 'package:flatplan/src/components/connect_texts.dart';
import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/providers/remote_connect.dart';

import 'localized_app.dart';

/// The English sentence a wizard shows for [problem], or null when there is
/// none: what a controller test compares a `connectError` against.
String? connectErrorEnglish(ConnectProblem? problem) =>
    problem == null ? null : connectProblemText(enL10n, problem);

/// The English line the folder field shows for [check], or null when there is
/// none.
String? folderCheckEnglish(FolderCheck? check) =>
    check == null ? null : folderCheckText(enL10n, check);

/// The English line under GitHub's repository field for [hint], or null when
/// there is none.
String? listHintEnglish(GitHubListHint? hint) =>
    hint == null ? null : gitHubListHintText(enL10n, hint);
