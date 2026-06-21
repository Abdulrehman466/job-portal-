import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../jobs/domain/entities/job_entity.dart';
import '../../domain/entities/application_entity.dart';
import '../providers/application_provider.dart';

/// Apply flow: pick/confirm a resume (PDF/DOC, max 5MB), write an optional
/// cover letter, then submit. Resume is uploaded to Firebase Storage and
/// its URL is attached to the application document in Firestore.
class ApplyScreen extends ConsumerStatefulWidget {
  final JobEntity job;
  const ApplyScreen({super.key, required this.job});

  @override
  ConsumerState<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends ConsumerState<ApplyScreen> {
  final _coverLetterCtrl = TextEditingController();
  PlatformFile? _pickedResume;
  bool _submitting = false;

  Future<void> _pickResume() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx'],
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    final sizeMb = file.size / (1024 * 1024);
    if (sizeMb > AppConstants.maxResumeSizeMb) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File too large — max ${AppConstants.maxResumeSizeMb}MB')),
        );
      }
      return;
    }
    setState(() => _pickedResume = file);
  }

  Future<void> _submit() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;
    if (_pickedResume == null && (user.resumeUrl == null || user.resumeUrl!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please attach a resume to apply.')));
      return;
    }

    setState(() => _submitting = true);
    String resumeUrl = user.resumeUrl ?? '';

    if (_pickedResume != null && _pickedResume!.path != null) {
      final url = await ref.read(applicationControllerProvider.notifier).uploadResume(
            user.id,
            _pickedResume!.path!,
            _pickedResume!.name,
          );
      if (url == null) {
        setState(() => _submitting = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Resume upload failed. Try again.')));
        }
        return;
      }
      resumeUrl = url;
    }

    final application = ApplicationEntity(
      id: '',
      jobId: widget.job.id,
      jobTitle: widget.job.title,
      companyName: widget.job.companyName,
      companyLogo: widget.job.companyLogo,
      applicantId: user.id,
      applicantName: user.name,
      applicantEmail: user.email,
      resumeUrl: resumeUrl,
      coverLetter: _coverLetterCtrl.text.trim().isEmpty ? null : _coverLetterCtrl.text.trim(),
      appliedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final ok = await ref.read(applicationControllerProvider.notifier).apply(application);
    setState(() => _submitting = false);

    if (mounted) {
      if (ok) {
        ref.invalidate(myApplicationsProvider);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('🎉 Application submitted!')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not submit application.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Apply for this role')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.job.title, style: theme.textTheme.headlineSmall),
            Text(widget.job.companyName, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 24),
            Text('Resume', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            InkWell(
              onTap: _pickResume,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.dividerColor, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.description_outlined, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _pickedResume?.name ??
                            (user?.resumeUrl != null && user!.resumeUrl!.isNotEmpty
                                ? 'Use resume on file'
                                : 'Tap to upload PDF/DOC (max 5MB)'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(Icons.upload_file_rounded),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('Cover letter (optional)', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _coverLetterCtrl,
              maxLines: 6,
              decoration: const InputDecoration(hintText: 'Tell the recruiter why you are a great fit...'),
            ),
            const SizedBox(height: 28),
            PrimaryButton(label: 'Submit application', isLoading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
