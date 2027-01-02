import 'dart:async';

import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/theme/theme_extensions.dart';
import 'package:hiddify/features/connection/model/connection_status.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/network_check/notifier/network_check_provider.dart';
import 'package:hiddify/features/network_check/widget/network_check_page.dart';
import 'package:hiddify/hiddifycore/generated/v2/hcore/hcore.pb.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class _FakeConnection extends ConnectionNotifier {
  _FakeConnection(this.status, {this.emitStatus = true});
  final ConnectionStatus status;
  final bool emitStatus;

  @override
  Stream<ConnectionStatus> build() async* {
    if (emitStatus) {
      yield status;
    } else {
      await Completer<void>().future;
    }
  }
}

NetworkCheckTarget _target(String name, NetworkCheckStatus status, {String detail = ''}) =>
    NetworkCheckTarget(name: name, status: status, detail: detail, durationMs: Int64(42));

void main() {
  late StreamController<NetworkCheckReport> reports;
  late int runs;
  late GoRouter router;

  Future<Translations> show(
    WidgetTester tester, {
    ConnectionStatus status = const ConnectionStatus.disconnected(),
    bool connectionLoading = false,
  }) async {
    reports = StreamController<NetworkCheckReport>.broadcast();
    addTearDown(reports.close);
    runs = 0;
    final container = ProviderContainer(
      overrides: [
        translationsProvider.overrideWith((ref) => AppLocale.en.build()),
        connectionNotifierProvider.overrideWith(() => _FakeConnection(status, emitStatus: !connectionLoading)),
        networkCheckProvider.overrideWith((ref) {
          runs++;
          return reports.stream;
        }),
      ],
    );
    addTearDown(container.dispose);
    router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, _) => const NetworkCheckPage(),
          routes: [
            GoRoute(
              path: 'proxies',
              name: 'proxies',
              builder: (_, _) => const Scaffold(body: Text('Proxy list opened')),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    final t = await container.read(translationsProvider.future);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          theme: ThemeData(extensions: const [ConnectionButtonTheme.light]),
        ),
      ),
    );
    await tester.pump();
    return t;
  }

  testWidgets('the check runs only when asked, and the report fills in up to a suggestion', (tester) async {
    final t = await show(tester);
    final nc = t.pages.networkCheck;
    expect(runs, 0);

    await tester.tap(find.text(nc.start));
    await tester.pump();
    expect(runs, 1);

    reports.add(
      NetworkCheckReport(
        results: [
          NetworkCheckResult(
            id: NetworkCheckId.NETWORK_CHECK_TLS,
            status: NetworkCheckStatus.NETWORK_CHECK_STATUS_CHECKING,
            targets: [_target('www.google.com', NetworkCheckStatus.NETWORK_CHECK_STATUS_CHECKING)],
          ),
        ],
      ),
    );
    await tester.pump();
    expect(find.text(nc.checks.tls.title), findsOneWidget);
    expect(find.text(nc.suggestion.dnsTunnel.title), findsNothing);
    // no second run while one runs
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((w) => w is FilledButton)).onPressed, isNull);

    reports.add(
      NetworkCheckReport(
        done: true,
        suggestion: NetworkSuggestion.NETWORK_SUGGESTION_DNS_TUNNEL,
        results: [
          NetworkCheckResult(
            id: NetworkCheckId.NETWORK_CHECK_TLS,
            status: NetworkCheckStatus.NETWORK_CHECK_STATUS_FAILED,
            targets: [
              _target('www.google.com', NetworkCheckStatus.NETWORK_CHECK_STATUS_FAILED, detail: 'connection reset'),
            ],
          ),
          NetworkCheckResult(
            id: NetworkCheckId.NETWORK_CHECK_SYSTEM_DNS,
            status: NetworkCheckStatus.NETWORK_CHECK_STATUS_OK,
            targets: [_target('www.google.com', NetworkCheckStatus.NETWORK_CHECK_STATUS_OK)],
          ),
        ],
      ),
    );
    await tester.pump();
    expect(find.text(nc.suggestion.dnsTunnel.title), findsOneWidget);
    expect(find.text(t.pages.proxies.title), findsOneWidget);
    expect(find.text(t.pages.proxies.connectToSeeProxies), findsOneWidget);
    await tester.tap(find.text(t.pages.proxies.title));
    await tester.pumpAndSettle();
    expect(find.text('Proxy list opened'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('${nc.status.failed} · ${nc.answered(ok: 0, total: 1)}'), findsOneWidget);
    expect(find.text('${nc.status.ok} · ${nc.answered(ok: 1, total: 1)}'), findsOneWidget);

    // a check opens the servers it tried, and why one failed
    await tester.tap(find.text(nc.checks.tls.title));
    await tester.pumpAndSettle();
    expect(find.text('connection reset'), findsOneWidget);
    expect(find.text(nc.time(ms: 42)), findsOneWidget);

    await tester.tap(find.text(nc.again));
    await tester.pump();
    expect(runs, 2);
  });

  // OS lab: with QUIC blocked the page still said that any protocol should work
  for (final blocked in [true, false]) {
    testWidgets('an open network with QUIC ${blocked ? "blocked" : "working"}', (tester) async {
      final t = await show(tester);
      final s = t.pages.networkCheck.suggestion;
      await tester.tap(find.text(t.pages.networkCheck.start));
      await tester.pump();
      reports.add(
        NetworkCheckReport(
          done: true,
          suggestion: NetworkSuggestion.NETWORK_SUGGESTION_OPEN,
          results: [
            NetworkCheckResult(
              id: NetworkCheckId.NETWORK_CHECK_QUIC,
              status: blocked
                  ? NetworkCheckStatus.NETWORK_CHECK_STATUS_FAILED
                  : NetworkCheckStatus.NETWORK_CHECK_STATUS_OK,
            ),
          ],
        ),
      );
      await tester.pump();
      expect(find.text(s.openNoUdp.text), blocked ? findsOneWidget : findsNothing);
      expect(find.text(s.open.text), blocked ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('network check errors redact profile links and credentials', (tester) async {
    final t = await show(tester);
    final nc = t.pages.networkCheck;
    await tester.tap(find.text(nc.start));
    await tester.pump();
    reports.addError(
      StateError(
        'probe failed for vless://12345678-1234-1234-1234-123456789abc@example.com:443 token=super-secret-value',
      ),
    );
    await tester.pump();
    expect(find.textContaining('<link>'), findsOneWidget);
    expect(find.textContaining('<redacted>'), findsOneWidget);
    expect(find.textContaining('super-secret-value'), findsNothing);
    expect(find.textContaining('example.com'), findsNothing);
  });

  testWidgets('network check target names and failure details redact hosts, addresses and credentials', (tester) async {
    final t = await show(tester);
    final nc = t.pages.networkCheck;
    await tester.tap(find.text(nc.start));
    await tester.pump();
    reports.add(
      NetworkCheckReport(
        done: true,
        results: [
          NetworkCheckResult(
            id: NetworkCheckId.NETWORK_CHECK_TLS,
            status: NetworkCheckStatus.NETWORK_CHECK_STATUS_FAILED,
            targets: [
              _target(
                'probe.example.com',
                NetworkCheckStatus.NETWORK_CHECK_STATUS_FAILED,
                detail: 'failed at 203.0.113.7 token=target-secret vless://12345678-1234-1234-1234-123456789abc@example.com:443',
              ),
            ],
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.tap(find.text(nc.checks.tls.title));
    await tester.pumpAndSettle();
    expect(find.textContaining('probe.example.com'), findsNothing);
    expect(find.textContaining('203.0.113.7'), findsNothing);
    expect(find.textContaining('target-secret'), findsNothing);
    expect(find.textContaining('example.com'), findsNothing);
    expect(find.textContaining('<domain>.com'), findsOneWidget);
    expect(find.textContaining('<ipv4>'), findsOneWidget);
    expect(find.textContaining('<redacted>'), findsOneWidget);
    expect(find.textContaining('<link>'), findsOneWidget);
  });

  testWidgets('while connection status is loading the check stays disabled', (tester) async {
    final t = await show(tester, connectionLoading: true);
    final nc = t.pages.networkCheck;
    expect(find.text(nc.disconnectFirst), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((w) => w is FilledButton)).onPressed, isNull);
    expect(runs, 0);
  });

  testWidgets('while connected the check does not run', (tester) async {
    final t = await show(tester, status: const ConnectionStatus.connected());
    final nc = t.pages.networkCheck;
    expect(find.text(nc.disconnectFirst), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byWidgetPredicate((w) => w is FilledButton)).onPressed, isNull);
    expect(runs, 0);
  });
}

