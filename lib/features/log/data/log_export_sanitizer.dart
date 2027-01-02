import 'dart:convert';
import 'dart:io';

import 'package:hiddify/features/crash_report/data/report_scrub.dart';

/// Creates a separate, scrubbed copy for a user-initiated log export.
/// The original diagnostic file remains untouched for local troubleshooting.
Future<File> createSanitizedLogExport(File source) async {
  final content = utf8.decode(await source.readAsBytes(), allowMalformed: true);
  final sanitized = scrubReportText(content).replaceAllMapped(
    RegExp(
      r'''\\b((?:proxy-)?authorization\\s*[:=]\\s*)(?:bearer|basic)\\s+[^\\s"',;}]+''',
      caseSensitive: false,
    ),
    (match) => '${match[1]}<redacted>',
  );
  final target = File('${source.path}.sanitized.txt');
  await target.writeAsString(sanitized, flush: true);
  return target;
}
