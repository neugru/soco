import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soco/src/core/domain/app_failure.dart';
import 'package:soco/src/core/providers/repository_providers.dart';
import 'package:soco/src/core/theme/theme.dart';
import 'package:soco/src/core/widgets/widgets.dart';
import 'package:soco/src/features/beans/domain/bean.dart';
import 'package:soco/src/features/beans/presentation/beans_providers.dart';

/// Add/edit form screen for coffee beans.
class BeanFormScreen extends ConsumerStatefulWidget {
  /// Creates a [BeanFormScreen]. When [beanId] is `null`, a new bean is
  /// created.
  const new({super.key, this.beanId});

  /// Bean UUID when editing an existing bean.
  final String? beanId;

  @override
  ConsumerState<BeanFormScreen> createState() => _BeanFormScreenState();
}

class _BeanFormScreenState extends ConsumerState<BeanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _roasterController = TextEditingController();
  final _nameController = TextEditingController();
  final _originController = TextEditingController();
  final _processController = TextEditingController();
  final _roastLevelController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _roastDate;
  Bean? _existing;
  bool _hydrated = false;
  bool _saving = false;

  @override
  void dispose() {
    _roasterController.dispose();
    _nameController.dispose();
    _originController.dispose();
    _processController.dispose();
    _roastLevelController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _hydrate(Bean bean) {
    if (_hydrated) return;
    _hydrated = true;
    _existing = bean;
    _roasterController.text = bean.roaster;
    _nameController.text = bean.name;
    _originController.text = bean.origin ?? '';
    _processController.text = bean.process ?? '';
    _roastLevelController.text = bean.roastLevel ?? '';
    _weightController.text = bean.weightG == null
        ? ''
        : (bean.weightG == bean.weightG!.roundToDouble()
              ? bean.weightG!.round().toString()
              : bean.weightG!.toString());
    _notesController.text = bean.notes ?? '';
    _roastDate = bean.roastDate;
  }

  Future<void> _pickRoastDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _roastDate?.toLocal() ?? now,
      firstDate: DateTime(2015),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null) {
      setState(
        () => _roastDate = DateTime.utc(picked.year, picked.month, picked.day),
      );
    }
  }

  String? _trimOrNull(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);

    try {
      final ids = ref.read(idGeneratorProvider);
      final now = DateTime.now().toUtc();
      final beanId = _existing?.id ?? ids.newId();
      final weightText = _weightController.text.trim();
      final weightG = weightText.isEmpty ? null : double.parse(weightText);

      final bean = Bean(
        id: beanId,
        userId: _existing?.userId,
        roaster: _roasterController.text.trim(),
        name: _nameController.text.trim(),
        origin: _trimOrNull(_originController),
        process: _trimOrNull(_processController),
        roastLevel: _trimOrNull(_roastLevelController),
        roastDate: _roastDate,
        weightG: weightG,
        notes: _trimOrNull(_notesController),
        archived: _existing?.archived ?? false,
        createdAt: _existing?.createdAt ?? now,
        updatedAt: now,
      );

      await ref.read(beanRepositoryProvider).save(bean);
      if (mounted) {
        context.go('/beans/$beanId');
      }
    } on AppFailure catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message)));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.beanId != null;

    if (isEditing && !_hydrated) {
      final beanAsync = ref.watch(beanDetailProvider(widget.beanId!));
      return Scaffold(
        appBar: AppBar(title: const Text('Edit bean')),
        body: AsyncValueWidget<Bean?>(
          value: beanAsync,
          loadingLabel: 'Loading bean...',
          errorMessage: 'Unable to load bean.',
          onRetry: () => ref.invalidate(beanDetailProvider(widget.beanId!)),
          data: (bean) {
            if (bean == null) {
              return EmptyStateView(
                icon: Icons.grain_outlined,
                title: 'Bean not found',
                subtitle: 'This bean may have been deleted.',
                actionLabel: 'Back to beans',
                onAction: () => context.go('/beans'),
              );
            }
            _hydrate(bean);
            return _buildFormBody(isEditing: true);
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit bean' : 'New bean')),
      body: _buildFormBody(isEditing: isEditing),
    );
  }

  Widget _buildFormBody({required bool isEditing}) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final dateFmt = DateFormat.yMMMd();

    final roastDateLabel = _roastDate == null
        ? 'Select roast date (optional)'
        : 'Roast date: ${dateFmt.format(_roastDate!.toLocal())}';

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomInset + AppSpacing.xxl),
      child: PageContainer(
        maxWidth: 720,
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HairlineCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BEAN DETAILS',
                      style: AppTypography.microLabel(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _roasterController,
                      decoration: const InputDecoration(
                        labelText: 'Roaster',
                        hintText: 'e.g. The Barn, Five Elephant, Tim Wendelboe',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter a roaster name.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Bean name',
                        hintText: 'e.g. Worka Sakaro, Finca Tamana',
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter a bean name.'
                          : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final originField = TextFormField(
                          controller: _originController,
                          decoration: const InputDecoration(
                            labelText: 'Origin (optional)',
                            hintText: 'e.g. Ethiopia',
                          ),
                          textInputAction: TextInputAction.next,
                        );
                        final processField = TextFormField(
                          controller: _processController,
                          decoration: const InputDecoration(
                            labelText: 'Process (optional)',
                            hintText: 'e.g. Washed, Natural',
                          ),
                          textInputAction: TextInputAction.next,
                        );
                        final roastLevelField = TextFormField(
                          controller: _roastLevelController,
                          decoration: const InputDecoration(
                            labelText: 'Roast level (optional)',
                            hintText: 'e.g. Light, Medium',
                          ),
                          textInputAction: TextInputAction.next,
                        );
                        final weightField = TextFormField(
                          controller: _weightController,
                          decoration: const InputDecoration(
                            labelText: 'Bag weight (g)',
                            hintText: 'e.g. 250',
                          ),
                          textInputAction: TextInputAction.next,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return null;
                            final parsed = double.tryParse(v.trim());
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a weight > 0.';
                            }
                            return null;
                          },
                        );

                        if (constraints.maxWidth < 440) {
                          return Column(
                            children: [
                              originField,
                              const SizedBox(height: AppSpacing.md),
                              processField,
                              const SizedBox(height: AppSpacing.md),
                              roastLevelField,
                              const SizedBox(height: AppSpacing.md),
                              weightField,
                            ],
                          );
                        }

                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: originField),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(child: processField),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(child: roastLevelField),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(child: weightField),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickRoastDate,
                            icon: const Icon(Icons.calendar_today_outlined),
                            label: Text(roastDateLabel),
                          ),
                        ),
                        if (_roastDate != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          IconButton(
                            onPressed: () => setState(() => _roastDate = null),
                            tooltip: 'Clear roast date',
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Tasting notes (optional)',
                        hintText: 'Flavor profile, resting recommendations',
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.end,
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => context.go(
                              isEditing ? '/beans/${widget.beanId}' : '/beans',
                            ),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: _saving ? null : _save,
                      child: Text(
                        _saving
                            ? 'Saving...'
                            : isEditing
                            ? 'Save changes'
                            : 'Save bean',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
