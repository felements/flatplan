@Tags(['integration'])
library;

import 'dart:io';

import 'package:flatplan/src/sync/remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_api.dart';
import 'package:flatplan/src/sync/s3/s3_marker.dart';
import 'package:flatplan/src/sync/s3/s3_remote_store.dart';
import 'package:flatplan/src/sync/s3/s3_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/io_client.dart';

import 'support/s3_servers.dart';

/// Virtual-hosted style against Garage, which serves buckets under
/// `<bucket>.s3.garage.localhost`. The client connects every request to
/// 127.0.0.1, so the test does not depend on how this machine resolves
/// `*.localhost`; the Host header and the signature still carry the
/// bucket's host name.
void main() {
  final servers = S3IntegrationServers.load();

  group('S3 virtual-hosted style', skip: s3SkipReason(servers, 'garage'), () {
    test('the store round-trips with the bucket in the host name', () async {
      final server = servers!.byTarget('garage')!;
      final port = Uri.parse(server.endpoint).port;
      final settings = S3Settings(
        endpoint: 'http://${server.virtualHostDomain}:$port',
        region: server.region,
        bucket: server.bucket,
        folder: freshFolder(),
        addressing: S3Addressing.virtualHost,
        accessKeyId: server.accessKeyId,
      );
      expect(
        settings.requestHost,
        '${server.bucket}.${server.virtualHostDomain}',
      );
      final hosts = <String>[];
      final client = IOClient(
        HttpClient()
          ..connectionFactory = (uri, proxyHost, proxyPort) {
            hosts.add(uri.host);
            return Socket.startConnect(InternetAddress.loopbackIPv4, port);
          },
      );
      final api = S3Api(
        client: client,
        settings: settings,
        secretAccessKey: server.secretAccessKey,
      );
      final id = newMarkerId();
      await api.putObject(
        settings.markerKey,
        markerContent(id),
        ifNoneMatch: '*',
      );
      final etag = (await api.listFolder(settings.prefix)).objects.single.etag;
      final store = S3RemoteStore(
        api: S3Api(
          client: client,
          settings: settings.copyWith(markerId: id, markerEtag: etag),
          secretAccessKey: server.secretAccessKey,
        ),
      );

      final versions = await store.writeBatch([
        const RemotePut(
          name: 'a.yaml',
          content: 'a: 1\n',
          expectedVersion: null,
        ),
      ]);
      expect(await store.listTree(), versions);
      expect((await store.read('a.yaml')).content, 'a: 1\n');
      await store.writeBatch([
        RemoteDelete(name: 'a.yaml', expectedVersion: versions['a.yaml']!),
      ]);
      expect(await store.listTree(), isEmpty);
      expect(hosts.toSet(), {settings.requestHost});
    });
  });
}
