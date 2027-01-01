import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/singbox/model/singbox_proxy_type.dart';

void main() {
  test('recognizes the supported proxy and tunnel types', () {
    const expected = <String, ProxyType>{
      'shadowsocks': ProxyType.shadowsocks,
      'vmess': ProxyType.vmess,
      'trojan': ProxyType.trojan,
      'anytls': ProxyType.anytls,
      'snell': ProxyType.snell,
      'trusttunnel': ProxyType.trusttunnel,
      'naive': ProxyType.naive,
      'wireguard': ProxyType.wireguard,
      'awg': ProxyType.awg,
      'hysteria': ProxyType.hysteria,
      'hysteria2': ProxyType.hysteria2,
      'ssh': ProxyType.ssh,
      'shadowtls': ProxyType.shadowtls,
      'vless': ProxyType.vless,
      'tuic': ProxyType.tuic,
      'juicity': ProxyType.juicity,
      'shadowquic': ProxyType.shadowquic,
      'mieru': ProxyType.mieru,
      'socks': ProxyType.socks,
      'http': ProxyType.http,
    };

    for (final entry in expected.entries) {
      expect(
        ProxyType.fromJson(entry.key),
        entry.value,
        reason: 'The app should recognize ${entry.key} profiles.',
      );
    }
  });

  test('does not treat Reality or Vision as separate proxy types', () {
    expect(ProxyType.fromJson('reality'), ProxyType.unknown);
    expect(ProxyType.fromJson('vision'), ProxyType.unknown);
    expect(ProxyType.fromJson('vless'), ProxyType.vless);
  });

  test('unknown protocol names remain unknown', () {
    expect(ProxyType.fromJson('not-a-real-protocol'), ProxyType.unknown);
  });
}
