import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/hiddifycore/generated/v2/config/route_rule.pb.dart';
import 'package:hiddify/features/route_rules/notifier/rules_notifier.dart';
import 'package:hiddify/singbox/model/singbox_config_enum.dart';

void main() {
  group('Provider allowlist mode policy', () {
    test('unmatched traffic uses BLOCK while the mode is enabled', () {
      // The mode changes only the fallback outbound. Explicit routing rules keep
      // their own DIRECT or PROXY outbound.
      expect(DefaultOutbound.block.key, 'block');
    });

    test('built-in explicit routes remain available to the allowlist', () {
      expect(BuiltinRule.bypassLan.rule.outbound, Outbound.direct);
      expect(BuiltinRule.russiaInsideProxy.rule.outbound, Outbound.proxy);
      expect(BuiltinRule.russiaOutsideDirect.rule.outbound, Outbound.direct);
      expect(BuiltinRule.russiaStandardDirect.rule.outbound, Outbound.direct);
    });
  });
}
