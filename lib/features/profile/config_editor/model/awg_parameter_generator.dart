import 'dart:convert';
import 'dart:math';

/// Generates a conservative AmneziaWG 3.1 obfuscation block.
///
/// The resulting values are intended to be copied to the matching server
/// configuration. They do not create a server or client key pair.
Map<String, dynamic> generateAwg31Parameters() {
  final random = Random.secure();
  int between(int min, int max) => min + random.nextInt(max - min + 1);
  final protectionKey = base64Encode(
    List<int>.generate(32, (_) => random.nextInt(256), growable: false),
  );

  return {
    'jc': between(4, 8),
    'jmin': between(64, 128),
    'jmax': between(400, 900),
    // Header Protection requires at least 12 bytes of S1-S4 padding.
    's1': between(16, 48),
    's2': between(16, 48),
    's3': between(16, 32),
    's4': between(12, 24),
    // Compatibility values are recommended when Header Protection is enabled.
    'h1': '1',
    'h2': '2',
    'h3': '3',
    'h4': '4',
    'header_protection_key': protectionKey,
    'content_padding_addition': '16-48',
    'rekey_after_time': '120-180',
    'rekey_timeout': '4-8',
    'reject_after_time': '180-300',
    'keepalive_timeout': '10-20',
    'max_handshake_attempts': '10-20',
    'random_trailers': true,
    'disable_cookies': false,
  };
}
