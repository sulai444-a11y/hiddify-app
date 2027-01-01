import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/singbox/model/singbox_proxy_type.dart';

void main() {
  test('recognizes imported Shadowsocks outbounds', () {
    expect(ProxyType.fromJson('shadowsocks'), ProxyType.shadowsocks);
  });
}
