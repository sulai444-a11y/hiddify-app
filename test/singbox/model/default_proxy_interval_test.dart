import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/singbox/model/singbox_config_enum.dart';
void main() {
  test('default server health checks run every five minutes; gaming stays at one minute', () {
    expect(DefaultProxy.lowest.defaultCheckInterval, const Duration(minutes: 5));
    expect(DefaultProxy.stable.defaultCheckInterval, const Duration(minutes: 5));
    expect(DefaultProxy.spread.defaultCheckInterval, const Duration(minutes: 5));
    expect(DefaultProxy.gaming.defaultCheckInterval, const Duration(minutes: 1));
  });
}
