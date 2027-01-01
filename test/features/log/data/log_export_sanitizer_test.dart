import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/features/log/data/log_export_sanitizer.dart';

void main() {
  test('exports a scrubbed copy and leaves the original log unchanged', () async {
    final directory = await Directory.systemTemp.createTemp('sultan-log-export-test-');
    addTearDown(() => directory.delete(recursive: true));

    final source = File('${directory.path}/app.log');
    const original = 'connect vless://user:secret@example.com:443 and 192.0.2.10';
    await source.writeAsString(original);

    final exported = await createSanitizedLogExport(source);
    final exportedText = await exported.readAsString();

    expect(exported.path, isNot(source.path));
    expect(await source.readAsString(), original);
    expect(exportedText, contains('<link>'));
    expect(exportedText, contains('<ipv4>'));
    expect(exportedText, isNot(contains('user:secret')));
    expect(exportedText, isNot(contains('192.0.2.10')));
  });
}
