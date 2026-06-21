import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                  backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                  child: user.photoUrl == null
                      ? Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : '?', style: theme.textTheme.headlineMedium)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(user.name, style: theme.textTheme.headlineSmall),
                Text(user.email, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 6),
                Chip(label: Text(user.role == UserRole.recruiter ? 'Recruiter' : 'Job Seeker')),
              ],
            ),
          ),
          const SizedBox(height: 28),
          _ProfileTile(icon: Icons.edit_outlined, label: 'Edit profile', onTap: () => context.push('/profile/edit')),
          _ProfileTile(icon: Icons.description_outlined, label: 'My resume', onTap: () => context.push('/profile/edit')),
          if (user.role == UserRole.jobSeeker)
            _ProfileTile(icon: Icons.assignment_outlined, label: 'My applications', onTap: () => context.push('/applications')),
          if (user.role == UserRole.jobSeeker)
            _ProfileTile(icon: Icons.bookmark_border_rounded, label: 'Saved jobs', onTap: () => context.push('/bookmarks')),
          if (user.role == UserRole.recruiter)
            _ProfileTile(icon: Icons.dashboard_outlined, label: 'Recruiter dashboard', onTap: () => context.push('/recruiter')),
          _ProfileTile(icon: Icons.settings_outlined, label: 'Settings', onTap: () => context.push('/settings')),
          _ProfileTile(icon: Icons.help_outline_rounded, label: 'Help & support', onTap: () {}),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded, color: Colors.red),
            label: const Text('Sign out', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ProfileTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right_rounded),
      contentPadding: EdgeInsets.zero,
    );
  }
}
