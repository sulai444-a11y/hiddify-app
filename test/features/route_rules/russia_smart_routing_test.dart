import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/features/route_rules/notifier/rules_notifier.dart';
import 'package:hiddify/hiddifycore/generated/v2/config/route_rule.pb.dart';

void main() {
  group('Russia Smart Routing built-in rules', () {
    test('LAN remains a separate DIRECT rule', () {
      final rule = BuiltinRule.bypassLan.rule;
      expect(rule.outbound, Outbound.direct);
      expect(rule.name, 'builtin:bypassLan');
    });

    test('blocked and selected global resources use a separate PROXY rule', () {
      final rule = BuiltinRule.russiaInsideProxy.rule;
      expect(rule.outbound, Outbound.proxy);
      expect(rule.ruleSets, [
        'https://github.com/itdoginfo/allow-domains/releases/latest/download/russia_inside.srs',
      ]);
    });

    test('Russian DIRECT lists are separate and never merged with PROXY', () {
      final outside = BuiltinRule.russiaOutsideDirect.rule;
      final standard = BuiltinRule.russiaStandardDirect.rule;
      expect(outside.outbound, Outbound.direct);
      expect(standard.outbound, Outbound.direct);
      expect(outside.ruleSets, [
        'https://github.com/itdoginfo/allow-domains/releases/latest/download/russia_outside.srs',
      ]);
      expect(standard.ruleSets, [
        'https://raw.githubusercontent.com/kyoresuas/ru-direct/release/ru-standard.singbox.srs',
      ]);
      expect(outside.name, isNot(standard.name));
    });

    test('the built-in Russian region rule remains DIRECT', () {
      expect(BuiltinRule.bypassRegion.rule.outbound, Outbound.direct);
    });
  });
}
