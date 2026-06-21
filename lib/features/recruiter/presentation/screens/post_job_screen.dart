import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../jobs/domain/entities/job_entity.dart';
import '../../../jobs/presentation/providers/job_provider.dart';

/// Job posting form used by recruiters. Free-text bullet fields
/// (responsibilities/requirements/skills) accept comma or newline
/// separated values and are split into lists on submit.
class PostJobScreen extends ConsumerStatefulWidget {
  final JobEntity? existingJob; // non-null when editing
  const PostJobScreen({super.key, this.existingJob});

  @override
  ConsumerState<PostJobScreen> createState() => _PostJobScreenState();
}

class _PostJobScreenState extends ConsumerState<PostJobScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existingJob?.title);
  late final _location = TextEditingController(text: widget.existingJob?.location);
  late final _description = TextEditingController(text: widget.existingJob?.description);
  late final _responsibilities = TextEditingController(text: widget.existingJob?.responsibilities.join('\n'));
  late final _requirements = TextEditingController(text: widget.existingJob?.requirements.join('\n'));
  late final _skills = TextEditingController(text: widget.existingJob?.skills.join(', '));
  late final _category = TextEditingController(text: widget.existingJob?.category);
  late final _minSalary = TextEditingController(text: widget.existingJob?.minSalary.toStringAsFixed(0));
  late final _maxSalary = TextEditingController(text: widget.existingJob?.maxSalary.toStringAsFixed(0));

  JobType _jobType = JobType.fullTime;
  ExperienceLevel _expLevel = ExperienceLevel.mid;
  bool _isRemote = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingJob != null) {
      _jobType = widget.existingJob!.jobType;
      _expLevel = widget.existingJob!.experienceLevel;
      _isRemote = widget.existingJob!.isRemote;
    }
  }

  List<String> _splitLines(String text) =>
      text.split(RegExp(r'[\n,]')).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _submitting = true);

    final job = JobEntity(
      id: widget.existingJob?.id ?? '',
      title: _title.text.trim(),
      companyId: user.companyId ?? '',
      companyName: 'Your Company', // ideally pulled from myCompanyProvider
      location: _location.text.trim(),
      isRemote: _isRemote,
      jobType: _jobType,
      experienceLevel: _expLevel,
      minSalary: double.tryParse(_minSalary.text) ?? 0,
      maxSalary: double.tryParse(_maxSalary.text) ?? 0,
      description: _description.text.trim(),
      responsibilities: _splitLines(_responsibilities.text),
      requirements: _splitLines(_requirements.text),
      skills: _splitLines(_skills.text),
      category: _category.text.trim().isEmpty ? 'General' : _category.text.trim(),
      postedAt: widget.existingJob?.postedAt ?? DateTime.now(),
    );

    final repo = ref.read(jobRepositoryProvider);
    if (widget.existingJob == null) {
      await repo.postJob(job);
    } else {
      await repo.updateJob(job);
    }

    setState(() => _submitting = false);

    if (mounted) {
      ref.invalidate(myPostedJobsProvider);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(widget.existingJob == null ? '✅ Job posted!' : '✅ Job updated!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(widget.existingJob == null ? 'Post a new job' : 'Edit job')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppTextField(controller: _title, label: 'Job title', hint: 'e.g. Senior Flutter Developer', validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            AppTextField(controller: _location, label: 'Location', hint: 'e.g. Karachi, Pakistan', validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, title: const Text('Remote friendly'), value: _isRemote, onChanged: (v) => setState(() => _isRemote = v)),
            const SizedBox(height: 8),
            Text('Job type', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: JobType.values.map((t) => ChoiceChip(label: Text(t.name), selected: _jobType == t, onSelected: (_) => setState(() => _jobType = t))).toList(),
            ),
            const SizedBox(height: 16),
            Text('Experience level', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ExperienceLevel.values.map((e) => ChoiceChip(label: Text(e.name), selected: _expLevel == e, onSelected: (_) => setState(() => _expLevel = e))).toList(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: AppTextField(controller: _minSalary, label: 'Min salary', keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(controller: _maxSalary, label: 'Max salary', keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(controller: _category, label: 'Category', hint: 'e.g. Engineering'),
            const SizedBox(height: 16),
            AppTextField(controller: _description, label: 'Description', maxLines: 5, validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            AppTextField(controller: _responsibilities, label: 'Responsibilities', hint: 'One per line', maxLines: 4),
            const SizedBox(height: 16),
            AppTextField(controller: _requirements, label: 'Requirements', hint: 'One per line', maxLines: 4),
            const SizedBox(height: 16),
            AppTextField(controller: _skills, label: 'Skills', hint: 'Comma separated, e.g. Flutter, Dart, Firebase'),
            const SizedBox(height: 28),
            PrimaryButton(label: widget.existingJob == null ? 'Publish job' : 'Save changes', isLoading: _submitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
