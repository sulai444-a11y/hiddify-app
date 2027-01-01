import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/core/router/dialog/dialog_notifier.dart';
import 'package:hiddify/features/profile/data/profile_entity.dart';
import 'package:hiddify/features/profile/notifier/profile_notifier.dart';
import 'package:hiddify/features/settings/data/config_option_repository.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class RestrictedNetworkPage extends ConsumerWidget {
  const RestrictedNetworkPage({super.key});

  static const _previousFragmentKey = 'restricted-network-previous-fragment';
  static const _previousQuicKey = 'restricted-network-previous-quic';

  Future<void> _setMode(WidgetRef ref, bool enabled) async {
    final preferences = ref.read(sharedPreferencesProvider).requireValue;
    if (enabled) {
      // Keep the user's settings so turning this preset off restores them.
      if (!preferences.containsKey(_previousFragmentKey)) {
        await preferences.setBool(_previousFragmentKey, ref.read(ConfigOptions.enableTlsFragment));
      }
      if (!preferences.containsKey(_previousQuicKey)) {
        await preferences.setBool(_previousQuicKey, ref.read(ConfigOptions.blockQuic));
      }
      await ref.read(ConfigOptions.enableTlsFragment.notifier).update(true);
      await ref.read(ConfigOptions.blockQuic.notifier).update(true);
    } else {
      final previousFragment = preferences.getBool(_previousFragmentKey);
      final previousQuic = preferences.getBool(_previousQuicKey);
      if (previousFragment != null) {
        await ref.read(ConfigOptions.enableTlsFragment.notifier).update(previousFragment);
      }
      if (previousQuic != null) {
        await ref.read(ConfigOptions.blockQuic.notifier).update(previousQuic);
      }
      await preferences.remove(_previousFragmentKey);
      await preferences.remove(_previousQuicKey);
    }
    await ref.read(ConfigOptions.restrictedNetworkMode.notifier).update(enabled);
  }

  Future<void> _addPsiphonProfile(BuildContext context, WidgetRef ref) async {
    final t = ref.read(translationsProvider).requireValue;
    final accepted = await ref.read(dialogNotifierProvider.notifier).showFreeProfileConsent(
      title: t.pages.settings.restrictedNetwork.psiphonTitle,
      consent: t.pages.settings.restrictedNetwork.psiphonConsent,
    );
    if (accepted != true) return;
    await ref.read(addProfileNotifierProvider.notifier).addManual(
      url: 'https://raw.githubusercontent.com/4n0nymou3/multi-proxy-config-fetcher/refs/heads/main/configs/hiddify/Anonymous_Psiphon.jsonc',
      userOverride: UserOverride(name: t.pages.settings.restrictedNetwork.psiphonTitle, updateInterval: 12),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider).requireValue;
    final enabled = ref.watch(ConfigOptions.restrictedNetworkMode);
    return Scaffold(
      appBar: AppBar(title: Text(t.pages.settings.restrictedNetwork.title)),
      body: ListView(
        children: [
          SwitchListTile.adaptive(
            secondary: const Icon(Icons.shield_moon_rounded),
            title: Text(t.pages.settings.restrictedNetwork.enable),
            subtitle: Text(t.pages.settings.restrictedNetwork.description),
            value: enabled,
            onChanged: (value) => _setMode(ref, value),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(t.pages.settings.restrictedNetwork.limitation),
          ),
          ListTile(
            leading: const Icon(Icons.network_check_rounded),
            title: Text(t.pages.settings.restrictedNetwork.checkNetwork),
            subtitle: Text(t.pages.settings.restrictedNetwork.checkNetworkHint),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.goNamed('networkCheck'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.public_rounded),
            title: Text(t.pages.settings.restrictedNetwork.psiphonTitle),
            subtitle: Text(t.pages.settings.restrictedNetwork.psiphonHint),
            trailing: const Icon(Icons.add_rounded),
            onTap: () => _addPsiphonProfile(context, ref),
          ),
        ],
      ),
    );
  }
}
