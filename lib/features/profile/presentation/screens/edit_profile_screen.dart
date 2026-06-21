import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../applications/presentation/providers/application_provider.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _name = TextEditingController(text: ref.read(currentUserProvider)?.name);
  late final _headline = TextEditingController(text: ref.read(currentUserProvider)?.headline);
  late final _skills = TextEditingController(text: ref.read(currentUserProvider)?.skills.join(', '));
  bool _saving = false;
  PlatformFile? _pickedResume;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppTextField(controller: _name, label: 'Full name'),
          const SizedBox(height: 16),
          AppTextField(controller: _headline, label: 'Headline', hint: 'e.g. Senior Flutter Developer'),
          const SizedBox(height: 16),
          AppTextField(controller: _skills, label: 'Skills', hint: 'Comma separated'),
          const SizedBox(height: 16),
          Text('Resume', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'doc', 'docx']);
              if (result != null && result.files.isNotEmpty) setState(() => _pickedResume = result.files.first);
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(border: Border.all(color: Theme.of(context).dividerColor), borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.description_outlined),
                  const SizedBox(width: 10),
                  Expanded(child: Text(_pickedResume?.name ?? (user.resumeUrl != null ? 'Resume on file — tap to replace' : 'Tap to upload resume'))),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Save changes',
            isLoading: _saving,
            onPressed: () async {
              setState(() => _saving = true);
              String? resumeUrl = user.resumeUrl;
              if (_pickedResume?.path != null) {
                resumeUrl = await ref.read(applicationControllerProvider.notifier).uploadResume(user.id, _pickedResume!.path!, _pickedResume!.name);
              }
              final updated = user.copyWith(
                name: _name.text.trim(),
                headline: _headline.text.trim(),
                skills: _skills.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList(),
                resumeUrl: resumeUrl,
              );
              await ref.read(authRepositoryProvider).updateProfile(updated);
              setState(() => _saving = false);
              if (mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
