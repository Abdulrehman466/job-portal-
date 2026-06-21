import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../domain/entities/job_filter.dart';
import '../providers/job_provider.dart';

/// Advanced filters: job type, experience level, remote-only, min salary,
/// location & category — all editing a local draft, applied atomically on
/// "Apply filters" so partial edits don't re-trigger queries mid-interaction.
class FilterBottomSheet extends ConsumerStatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  ConsumerState<FilterBottomSheet> createState() => _FilterBottomSheetState();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const FilterBottomSheet(),
    );
  }
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
  late JobFilter _draft;
  final _locationCtrl = TextEditingController();
  double _minSalary = 0;

  static const categories = ['Engineering', 'Design', 'Marketing', 'Sales', 'Product', 'Finance', 'HR', 'Operations'];

  @override
  void initState() {
    super.initState();
    _draft = ref.read(jobFilterProvider);
    _locationCtrl.text = _draft.location ?? '';
    _minSalary = _draft.minSalary ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filters', style: theme.textTheme.headlineSmall),
                  TextButton(
                    onPressed: () => setState(() {
                      _draft = const JobFilter();
                      _locationCtrl.clear();
                      _minSalary = 0;
                    }),
                    child: const Text('Reset'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Job type', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: JobType.values.map((t) {
                  final selected = _draft.jobTypes.contains(t);
                  return FilterChip(
                    label: Text(_label(t)),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      final list = [..._draft.jobTypes];
                      v ? list.add(t) : list.remove(t);
                      _draft = _draft.copyWith(jobTypes: list);
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Experience level', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ExperienceLevel.values.map((e) {
                  final selected = _draft.experienceLevels.contains(e);
                  return FilterChip(
                    label: Text(_expLabel(e)),
                    selected: selected,
                    onSelected: (v) => setState(() {
                      final list = [..._draft.experienceLevels];
                      v ? list.add(e) : list.remove(e);
                      _draft = _draft.copyWith(experienceLevels: list);
                    }),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              Text('Category', style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: categories.map((c) {
                  final selected = _draft.category == c;
                  return ChoiceChip(
                    label: Text(c),
                    selected: selected,
                    onSelected: (v) => setState(() => _draft = _draft.copyWith(category: v ? c : null, clearCategory: !v)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Remote only'),
                value: _draft.remoteOnly,
                onChanged: (v) => setState(() => _draft = _draft.copyWith(remoteOnly: v)),
              ),
              const SizedBox(height: 8),
              Text('Minimum salary: \$${_minSalary.toStringAsFixed(0)}', style: theme.textTheme.titleMedium),
              Slider(
                value: _minSalary,
                min: 0,
                max: 300000,
                divisions: 30,
                label: '\$${_minSalary.toStringAsFixed(0)}',
                onChanged: (v) => setState(() => _minSalary = v),
              ),
              const SizedBox(height: 8),
              Text('Location', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextField(
                controller: _locationCtrl,
                decoration: const InputDecoration(hintText: 'e.g. New York, Karachi, London'),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: 'Apply filters',
                onPressed: () {
                  final updated = _draft.copyWith(
                    location: _locationCtrl.text.trim().isEmpty ? null : _locationCtrl.text.trim(),
                    clearLocation: _locationCtrl.text.trim().isEmpty,
                    minSalary: _minSalary > 0 ? _minSalary : null,
                    clearMinSalary: _minSalary == 0,
                  );
                  ref.read(jobFilterProvider.notifier).state = updated;
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _label(JobType t) => switch (t) {
        JobType.fullTime => 'Full-time',
        JobType.partTime => 'Part-time',
        JobType.contract => 'Contract',
        JobType.internship => 'Internship',
        JobType.remote => 'Remote',
      };

  String _expLabel(ExperienceLevel e) => switch (e) {
        ExperienceLevel.entry => 'Entry',
        ExperienceLevel.mid => 'Mid',
        ExperienceLevel.senior => 'Senior',
        ExperienceLevel.lead => 'Lead',
        ExperienceLevel.executive => 'Executive',
      };
}
