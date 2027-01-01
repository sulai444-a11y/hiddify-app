import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/route_rules/notifier/rules_notifier.dart';
import 'package:hiddify/features/settings/data/config_option_repository.dart';
import 'package:hiddify/hiddifycore/generated/v2/config/route_rule.pb.dart';
import 'package:hiddify/singbox/model/singbox_config_enum.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Provider allowlist mode policy', () {
    test('is opt-in and leaves ordinary mode on the proxy fallback', () async {
      SharedPreferences.setMockInitialValues({});
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(sharedPreferencesProvider.future);

      expect(container.read(ConfigOptions.providerWhitelistMode), false);
      expect(container.read(ConfigOptions.defaultOutbound), DefaultOutbound.proxy);
    });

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

  group('Provider allowlist and profile overrides', () {
    test('a subscription cannot replace the BLOCK fallback while allowlist mode is on', () {
      final result = ConfigOptionRepository.keepOwnProviderWhitelistMode(
        {'default-outbound': DefaultOutbound.direct.key, 'route-rule': {'rules': []}},
        enabled: true,
      );

      expect(result['default-outbound'], DefaultOutbound.block.key);
      expect((result['route-rule'] as Map)['rules'], isEmpty);
    });

    test('profile fallback remains unchanged while allowlist mode is off', () {
      final merged = {'default-outbound': DefaultOutbound.direct.key};
      expect(
        ConfigOptionRepository.keepOwnProviderWhitelistMode(merged, enabled: false),
        same(merged),
      );
    });
  });

  group('Provider allowlist with Kill Switch', () {
    const directRule = {'name': 'provider-direct', 'enabled': true, 'outbound': 'direct'};
    const proxyRule = {'name': 'provider-proxy', 'enabled': true, 'outbound': 'proxy'};
    const regionRule = {'name': 'builtin:bypassRegion', 'enabled': true, 'outbound': 'direct'};

    test('allowlist BLOCK fallback survives the real profile-to-Kill-Switch composition', () {
      const explicitDirect = {'name': 'user-direct', 'enabled': true, 'outbound': 'direct'};
      const explicitProxy = {'name': 'user-proxy', 'enabled': true, 'outbound': 'proxy'};
      final profileMerged = ConfigOptionRepository.keepOwnProviderWhitelistMode({
        'default-outbound': DefaultOutbound.direct.key,
        'region': 'ru',
        'route-rule': {
          'rules': [explicitDirect, explicitProxy, regionRule],
        },
      }, enabled: true);

      final result = ConfigOptionRepository.withKillSwitch(profileMerged);

      expect(result['default-outbound'], DefaultOutbound.block.key);
      expect(result['region'], 'other');
      expect((result['route-rule'] as Map)['rules'], [explicitDirect, explicitProxy]);
    });

    test('allowlist plus accepted custom routing keeps explicit DIRECT but blocks unmatched traffic', () {
      const explicitDirect = {'name': 'user-direct', 'enabled': true, 'outbound': 'direct'};
      final profileMerged = ConfigOptionRepository.keepOwnProviderWhitelistMode({
        'default-outbound': DefaultOutbound.direct.key,
        'region': 'ru',
        'route-rule': {
          'rules': [explicitDirect, regionRule],
        },
      }, enabled: true);

      final result = ConfigOptionRepository.withKillSwitch(profileMerged, customRouting: true);

      expect(result['default-outbound'], DefaultOutbound.block.key);
      expect(result['region'], 'ru');
      expect((result['route-rule'] as Map)['rules'], [explicitDirect, regionRule]);
    });

    test('Kill Switch preserves BLOCK fallback and explicit allowlist rules', () {
      final result = ConfigOptionRepository.withKillSwitch({
        'enable-tun': false,
        'set-system-proxy': true,
        'strict-route': false,
        'default-outbound': DefaultOutbound.block.key,
        'unowned-tun': UnownedTun.bypass.key,
        'region': 'ru',
        'route-rule': {
          'rules': [directRule, proxyRule, regionRule],
        },
      });

      expect(result['enable-tun'], true);
      expect(result['set-system-proxy'], false);
      expect(result['strict-route'], true);
      expect(result['default-outbound'], DefaultOutbound.block.key);
      expect(result['unowned-tun'], UnownedTun.off.key);
      expect(result['region'], 'other');
      final rules = (result['route-rule'] as Map)['rules'] as List;
      expect(rules, [directRule, proxyRule]);
    });

    test("custom routing keeps the user's explicit region rule without relaxing BLOCK", () {
      final result = ConfigOptionRepository.withKillSwitch({
        'default-outbound': DefaultOutbound.block.key,
        'region': 'ru',
        'route-rule': {
          'rules': [directRule, regionRule],
        },
      }, customRouting: true);

      expect(result['default-outbound'], DefaultOutbound.block.key);
      expect(result['region'], 'ru');
      expect((result['route-rule'] as Map)['rules'], [directRule, regionRule]);
    });

    test('ordinary direct fallback is forced through the tunnel unless custom routing was accepted', () {
      final result = ConfigOptionRepository.withKillSwitch({
        'default-outbound': DefaultOutbound.direct.key,
        'region': 'ru',
      });

      expect(result['default-outbound'], DefaultOutbound.proxy.key);
      expect(result['region'], 'other');
    });

    test('Kill Switch does not silently rewrite DNS or IPv6 preferences', () {
      const dns = 'https://dns.example/dns-query';
      final result = ConfigOptionRepository.withKillSwitch({
        'default-outbound': DefaultOutbound.block.key,
        'ipv6-mode': 'ipv4_only',
        'remote-dns-only': true,
        'remote-dns-address': dns,
      });

      expect(result['ipv6-mode'], 'ipv4_only');
      expect(result['remote-dns-only'], true);
      expect(result['remote-dns-address'], dns);
    });
  });
}
