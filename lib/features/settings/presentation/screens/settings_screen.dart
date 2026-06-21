import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/theme_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          RadioListTile<ThemeMode>(
            title: const Text('System default'),
            value: ThemeMode.system,
            groupValue: themeMode,
            onChanged: (v) => ref.read(themeModeProvider.notifier).set(v!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Light mode'),
            value: ThemeMode.light,
            groupValue: themeMode,
            onChanged: (v) => ref.read(themeModeProvider.notifier).set(v!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark mode'),
            value: ThemeMode.dark,
            groupValue: themeMode,
            onChanged: (v) => ref.read(themeModeProvider.notifier).set(v!),
          ),
          const Divider(height: 32),
          Text('Notifications', style: Theme.of(context).textTheme.titleLarge),
          SwitchListTile.adaptive(
            title: const Text('Push notifications'),
            subtitle: const Text('Application updates & new job matches'),
            value: true,
            onChanged: (_) {},
          ),
          SwitchListTile.adaptive(
            title: const Text('Email notifications'),
            value: true,
            onChanged: (_) {},
          ),
          const Divider(height: 32),
          Text('About', style: Theme.of(context).textTheme.titleLarge),
          const ListTile(contentPadding: EdgeInsets.zero, title: Text('Version'), trailing: Text('1.0.0')),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Privacy policy'), onTap: () {}),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Terms of service'), onTap: () {}),
        ],
      ),
    );
  }
}
