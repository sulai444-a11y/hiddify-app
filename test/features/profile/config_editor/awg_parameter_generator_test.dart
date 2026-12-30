import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/features/profile/config_editor/model/awg_parameter_generator.dart';

void main() {
  test('generates a valid AmneziaWG 3.1 Header Protection block', () {
    final generated = generateAwg31Parameters();

    expect(generated['jc'], inInclusiveRange(4, 8));
    expect(generated['jmin'], inInclusiveRange(64, 128));
    expect(generated['jmax'], inInclusiveRange(400, 900));
    for (final key in ['s1', 's2', 's3']) {
      expect(generated[key], greaterThanOrEqualTo(12));
    }
    expect(generated['s4'], greaterThanOrEqualTo(12));
    expect(generated['h1'], '1');
    expect(generated['h2'], '2');
    expect(generated['h3'], '3');
    expect(generated['h4'], '4');
    expect(
      base64Decode(generated['header_protection_key'] as String),
      hasLength(32),
    );
    expect(generated['random_trailers'], isTrue);
    expect(generated['disable_cookies'], isFalse);
    expect(generated, isNot(contains('i1')));
  });
}
