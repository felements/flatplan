# Privacy Policy

**Effective Date:** March 7, 2026

This Privacy Policy applies to the **FlatPlan** application (hereinafter referred to as "the Application"). 

## 1. Data Collection and Usage
The Application is a local, open-source tool. It does not collect, store, transmit, or share any personal data, user analytics, or telemetry. All processing is done locally on your device.

## 2. Internet Connection
The Application does not require an active internet connection to function. It does not communicate with any external servers unless you set up a remote vault yourself; see "Remote vaults" below.

## 3. Remote vaults

A GitLab vault sends your period files to the GitLab server you configured, a Gitea / Forgejo vault sends them to the Gitea or Forgejo server you configured, and a GitHub vault sends them only to the repository you picked on github.com, and nowhere else. The access token you enter is stored in your operating system's keychain or keystore, never in a plain file, and is sent only to that server. FlatPlan makes no request to any server until you create a remote vault.

An S3 vault sends your period files only to the endpoint and bucket you configured. The secret access key is stored in your operating system's keychain or keystore and is sent to no one: it only signs the requests, which carry the access key ID. The access key ID, the endpoint, the bucket and the folder are kept in FlatPlan's own vault list on your device. To recognise its folder, FlatPlan keeps a small `.flatplan-vault` object in it holding a random id and nothing else. While you set up the vault it writes and deletes a test object (`.flatplan-probe-…`) there, to check that the key may write.

A WebDAV vault sends your period files only to the folder address you entered. Your user name and that address are kept in the vault list on your device; the password is stored in your operating system's keychain or keystore and is sent only to that server. In the folder, FlatPlan keeps a small hidden file named `.flatplan-vault-` followed by 16 random characters, which marks the folder as the vault's; while connecting it also writes and deletes two short test files named `.flatplan-check-…`.

## 4. Third-Party Services
The Application does not use any third-party services, trackers, or advertising frameworks that could collect user information.

## 5. Open Source
The source code of the Application is publicly available. You can review it to verify our data handling practices at: [https://github.com/felements/flatplan]

## 6. Contact Information
If you have any questions or concerns about this Privacy Policy, please open an issue on our GitHub repository or contact the maintainer at: [https://github.com/felements/flatplan/issues]