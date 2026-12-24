import 'package:flatplan/src/providers/connect_problem.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flatplan/src/sync/sync_problem.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/connect_english.dart';

void main() {
  test('every empty field is named', () {
    expect(
      S3Field.values.map((f) => connectErrorEnglish(ConnectS3FieldMissing(f))),
      [
        'Enter the endpoint first.',
        'Enter the region first.',
        'Enter the bucket name first.',
        'Fill in every field first.',
        'Enter the access key ID first.',
        'Enter the secret access key first.',
      ],
    );
  });

  test('every invalid field says what it takes', () {
    expect(S3Field.values.map((f) => connectErrorEnglish(ConnectS3FieldInvalid(f))), [
      'Enter the endpoint as https://host or https://host:port, with nothing after it.',
      'A region has only letters, digits, dots, dashes and underscores, like eu-west-3.',
      'A bucket name has only letters, digits, dots, dashes and underscores, and is not . or .. alone.',
      'A folder name cannot be . or .. anywhere in its path.',
      'An access key ID has no spaces or slashes.',
      'Check this field.',
    ]);
  });

  test('virtual-hosted style names why it cannot reach the bucket', () {
    expect(
      S3VirtualHostProblem.values.map(
        (r) => connectErrorEnglish(ConnectS3VirtualHostUnsuitable(r)),
      ),
      [
        "Virtual-hosted style puts the bucket name in front of the server's host name, which an IP address or "
            'localhost cannot have. Choose path style.',
        "With dots in the bucket name, virtual-hosted style does not match the server's https certificate. "
            'Choose path style.',
        'Virtual-hosted style puts the bucket name into a host name, which cannot hold capital letters or underscores. '
            'Choose path style.',
      ],
    );
  });

  test(
    'a refused key asks to check it, not to replace it in the vault settings',
    () {
      expect(
        connectErrorEnglish(
          const ConnectS3KeyRejected(S3KeyRejection.unknownKey, 'AKIDX'),
        ),
        'The server does not know the access key ID AKIDX. Check it and try again.',
      );
      expect(
        connectErrorEnglish(
          const ConnectS3KeyRejected(S3KeyRejection.signatureMismatch, 'AKIDX'),
        ),
        'The server did not accept the signature: the secret access key does not belong to AKIDX, or a proxy '
        'changes the requests. Check it and try again.',
      );
    },
  );

  test('the rest', () {
    expect(
      connectErrorEnglish(
        const ConnectS3TlsTryHttp('nas.local', 'WRONG_VERSION_NUMBER'),
      ),
      'A secure connection to nas.local failed (WRONG_VERSION_NUMBER). If the server does not use https, type '
      'the endpoint with http:// in front.',
    );
    expect(
      connectErrorEnglish(const ConnectS3KeyReadOnly()),
      'This key can read the folder but not write to it. Give it permission to write and delete objects in the '
      'folder, or use another key.',
    );
    expect(
      connectErrorEnglish(const ConnectS3KeyReadOnly('Access Denied.')),
      contains('(Access Denied)'),
    );
    expect(
      connectErrorEnglish(const ConnectS3KeyCannotDelete()),
      'This key can write to the folder but not delete from it, and FlatPlan needs both. The test left a file '
      'whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.',
    );
    expect(
      connectErrorEnglish(const ConnectS3KeyCannotDelete('Access Denied.')),
      contains('(Access Denied)'),
    );
    expect(
      connectErrorEnglish(const ConnectS3MarkerUnreadable('hello')),
      'This folder holds a .flatplan-vault file that FlatPlan did not write (it begins with “hello”). '
      'Use another folder.',
    );
    expect(
      connectErrorEnglish(const ConnectS3OtherVault()),
      "This key reaches a different folder than the vault's: its .flatplan-vault file is missing or belongs to "
      "another vault. Use a key for this vault's bucket.",
    );
  });
}
