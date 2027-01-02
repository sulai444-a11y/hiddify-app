import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/features/log/data/log_export_sanitizer.dart';

void main() {
  test('exports a scrubbed copy and leaves the original log unchanged', () async {
    final directory = await Directory.systemTemp.createTemp('sultan-log-export-test-');
    addTearDown(() => directory.delete(recursive: true));

    final source = File('${directory.path}/app.log');
    const original = '''
connect vless://user:secret@example.com:443
host vpn.example.com
url https://control.example.net/api?token=top-secret
ip 192.0.2.10 and 2001:db8::1
id 123e4567-e89b-12d3-a456-426614174000
email admin@example.org
auth_token=abc123
Authorization: Bearer bearer-secret-value
proxy-authorization: Basic dXNlcjpwYXNz
''';
    await source.writeAsString(original);

    final exported = await createSanitizedLogExport(source);
    final exportedText = await exported.readAsString();

    expect(exported.path, isNot(source.path));
    expect(await source.readAsString(), original);

    for (final secret in [
      'user:secret',
      'vpn.example.com',
      'control.example.net',
      '192.0.2.10',
      '2001:db8::1',
      '123e4567-e89b-12d3-a456-426614174000',
      'admin@example.org',
      'top-secret',
      'abc123',
      'bearer-secret-value',
      'dXNlcjpwYXNz',
    ]) {
      expect(exportedText, isNot(contains(secret)), reason: 'Leaked: $secret');
    }

    for (final marker in [
      '<link>',
      '<domain>.com',
      '<ipv4>',
      '<ipv6>',
      '<uuid>',
      '<email>',
      '<redacted>',
    ]) {
      expect(exportedText, contains(marker), reason: 'Missing marker: $marker');
    }
  });

  test('does not fail on malformed UTF-8 in a diagnostic log', () async {
    final directory = await Directory.systemTemp.createTemp('sultan-log-bytes-test-');
    addTearDown(() => directory.delete(recursive: true));

    final source = File('${directory.path}/app.log');
    final original = [0x6c, 0x6f, 0x67, 0xff, 0xfe, 0x0a];
    await source.writeAsBytes(original);

    final exported = await createSanitizedLogExport(source);
    final exportedBytes = await exported.readAsBytes();

    expect(exported.path, isNot(source.path));
    expect(await source.readAsBytes(), original);
    expect(exportedBytes, isNotEmpty);
    expect(await exported.readAsString(), contains('log'));
  });
}
