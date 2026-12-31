import 'package:material_ui/material_ui.dart';

import '../models/awareness_resource.dart';
import '../services/awareness_resource_repository.dart';
import '../services/guidance_progress_repository.dart';
import '../services/saved_resource_repository.dart';

class AwarenessGuideScreen extends StatefulWidget {
  const AwarenessGuideScreen({super.key});

  @override
  State<AwarenessGuideScreen> createState() => _AwarenessGuideScreenState();
}

class _AwarenessGuideScreenState extends State<AwarenessGuideScreen> {
  final _repository = AwarenessResourceRepository();
  final _savedRepository = SavedResourceRepository();
  late Future<List<AwarenessResource>> _resources;
  AwarenessResourceCategory _selectedCategory =
      AwarenessResourceCategory.definitions;
  Set<String> _savedResourceIds = {};
  bool _savedResourcesLoading = true;
  bool _showSavedOnly = false;
  String? _bookmarkSaveError;
  Future<void> _bookmarkSaveQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _resources = _repository.loadResources();
    _loadSavedResources();
  }

  void _retry() => setState(() => _resources = _repository.loadResources());

  Future<void> _loadSavedResources() async {
    try {
      final savedIds = await _savedRepository.loadSavedResourceIds();
      if (mounted) {
        setState(() {
          _savedResourceIds = savedIds;
          _savedResourcesLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _savedResourcesLoading = false);
    }
  }

  void _toggleSavedResource(String resourceId) {
    final next = Set<String>.from(_savedResourceIds);
    if (!next.add(resourceId)) next.remove(resourceId);
    setState(() {
      _savedResourceIds = next;
      _bookmarkSaveError = null;
    });
    final snapshot = Set<String>.from(next);
    _bookmarkSaveQueue = _bookmarkSaveQueue.then((_) async {
      try {
        await _savedRepository.saveResourceIds(snapshot);
      } catch (_) {
        if (mounted) {
          setState(
            () => _bookmarkSaveError =
                'Saved resources could not be updated. Try again.',
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
      children: [
        Text(
          'Awareness Guide',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          'Definitions, rights, responsibilities, and practical guidance for using your tracker thoughtfully.',
          style: TextStyle(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        FutureBuilder<List<AwarenessResource>>(
          future: _resources,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Awareness resources could not be loaded.'),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            final resources = snapshot.data ?? const <AwarenessResource>[];
            final visibleResources = resources
                .where(
                  (resource) =>
                      !_showSavedOnly ||
                      _savedResourceIds.contains(resource.id),
                )
                .toList();
            final categoryResources = visibleResources
                .where((resource) => resource.category == _selectedCategory)
                .toList();
            final rights = visibleResources
                .where(
                  (resource) =>
                      resource.category == AwarenessResourceCategory.rights,
                )
                .toList();
            final responsibilities = visibleResources
                .where(
                  (resource) =>
                      resource.category ==
                      AwarenessResourceCategory.responsibilities,
                )
                .toList();
            final savedCount = resources
                .where((resource) => _savedResourceIds.contains(resource.id))
                .length;
            final showComparison =
                _selectedCategory == AwarenessResourceCategory.rights ||
                _selectedCategory == AwarenessResourceCategory.responsibilities;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Browse by topic',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    FilterChip(
                      avatar: const Icon(Icons.bookmarks_outlined, size: 18),
                      label: Text('Saved Resources ($savedCount)'),
                      selected: _showSavedOnly,
                      onSelected: _savedResourcesLoading
                          ? null
                          : (selected) =>
                                setState(() => _showSavedOnly = selected),
                    ),
                  ],
                ),
                if (_bookmarkSaveError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _bookmarkSaveError!,
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AwarenessResourceCategory.values.map((category) {
                    final count = visibleResources
                        .where((resource) => resource.category == category)
                        .length;
                    return ChoiceChip(
                      label: Text('${category.label} ($count)'),
                      selected: category == _selectedCategory,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = category),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                if (_showSavedOnly && visibleResources.isEmpty)
                  const _EmptySavedResources()
                else if (showComparison)
                  _RightsResponsibilitiesComparison(
                    rights: rights,
                    responsibilities: responsibilities,
                    savedResourceIds: _savedResourceIds,
                    onToggleSaved: _toggleSavedResource,
                  )
                else
                  _ResourceCategorySection(
                    category: _selectedCategory,
                    resources: categoryResources,
                    savedResourceIds: _savedResourceIds,
                    onToggleSaved: _toggleSavedResource,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _GuidanceChecklistSection extends StatefulWidget {
  const _GuidanceChecklistSection({
    required this.resources,
    required this.savedResourceIds,
    required this.onToggleSaved,
  });
  final List<AwarenessResource> resources;
  final Set<String> savedResourceIds;
  final ValueChanged<String> onToggleSaved;

  @override
  State<_GuidanceChecklistSection> createState() =>
      _GuidanceChecklistSectionState();
}

class _GuidanceChecklistSectionState extends State<_GuidanceChecklistSection> {
  final _repository = GuidanceProgressRepository();
  Set<String> _completedStepIds = {};
  bool _loading = true;
  String? _loadError;
  String? _saveError;
  Future<void> _saveQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    try {
      final completed = await _repository.loadCompletedSteps();
      if (mounted) {
        setState(() {
          _completedStepIds = completed;
          _loading = false;
          _loadError = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = 'Saved checklist progress could not be loaded.';
        });
      }
    }
  }

  void _toggleStep(String stepId, bool isComplete) {
    final next = Set<String>.from(_completedStepIds);
    if (isComplete) {
      next.add(stepId);
    } else {
      next.remove(stepId);
    }
    setState(() {
      _completedStepIds = next;
      _saveError = null;
    });
    final snapshot = Set<String>.from(next);
    _saveQueue = _saveQueue.then((_) async {
      try {
        await _repository.saveCompletedSteps(snapshot);
      } catch (_) {
        if (mounted) {
          setState(
            () => _saveError =
                'Progress could not be saved. Try checking the step again.',
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_loadError != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_loadError!),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _loading = true;
                  });
                  _loadProgress();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }

    final allSteps = widget.resources
        .expand((resource) => resource.checklistSteps)
        .toList();
    final completedCount = allSteps
        .where((step) => _completedStepIds.contains(step.id))
        .length;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Where to begin',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Start with one useful record, then follow the short walkthroughs below. Your checked steps are saved on this device.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onPrimaryContainer, height: 1.5),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: allSteps.isEmpty
                              ? 0
                              : completedCount / allSteps.length,
                          minHeight: 8,
                          backgroundColor: colors.surface.withValues(alpha: .6),
                          color: const Color(0xFF416B57),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$completedCount of ${allSteps.length} steps',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (_saveError != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(_saveError!, style: TextStyle(color: colors.error)),
          ),
        const SizedBox(height: 12),
        for (final resource in widget.resources)
          _GuidanceWalkthroughCard(
            resource: resource,
            completedStepIds: _completedStepIds,
            onStepChanged: _toggleStep,
            isSaved: widget.savedResourceIds.contains(resource.id),
            onToggleSaved: () => widget.onToggleSaved(resource.id),
          ),
      ],
    );
  }
}

class _GuidanceWalkthroughCard extends StatelessWidget {
  const _GuidanceWalkthroughCard({
    required this.resource,
    required this.completedStepIds,
    required this.onStepChanged,
    required this.isSaved,
    required this.onToggleSaved,
  });
  final AwarenessResource resource;
  final Set<String> completedStepIds;
  final void Function(String stepId, bool isComplete) onStepChanged;
  final bool isSaved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final completeCount = resource.checklistSteps
        .where((step) => completedStepIds.contains(step.id))
        .length;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    resource.title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$completeCount/${resource.checklistSteps.length}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _BookmarkButton(
                  resourceId: resource.id,
                  isSaved: isSaved,
                  onPressed: onToggleSaved,
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              resource.summary,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            for (final step in resource.checklistSteps)
              CheckboxListTile(
                value: completedStepIds.contains(step.id),
                onChanged: (value) => onStepChanged(step.id, value ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  step.text,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    decoration: completedStepIds.contains(step.id)
                        ? TextDecoration.lineThrough
                        : null,
                    color: completedStepIds.contains(step.id)
                        ? Theme.of(context).colorScheme.onSurfaceVariant
                        : null,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _RightsResponsibilitiesComparison extends StatelessWidget {
  const _RightsResponsibilitiesComparison({
    required this.rights,
    required this.responsibilities,
    required this.savedResourceIds,
    required this.onToggleSaved,
  });
  final List<AwarenessResource> rights;
  final List<AwarenessResource> responsibilities;
  final Set<String> savedResourceIds;
  final ValueChanged<String> onToggleSaved;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Rights & Responsibilities',
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 5),
      Text(
        'What you can expect from the tracker, and how to use it thoughtfully.',
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 14),
      LayoutBuilder(
        builder: (context, constraints) {
          final rightsPanel = _ComparisonPanel(
            badge: 'YOUR RIGHTS',
            resources: rights,
            tint: const Color(0xFFE7F0EA),
            badgeColor: const Color(0xFF315B48),
            icon: Icons.verified_user_outlined,
            savedResourceIds: savedResourceIds,
            onToggleSaved: onToggleSaved,
          );
          final responsibilitiesPanel = _ComparisonPanel(
            badge: 'YOUR RESPONSIBILITIES',
            resources: responsibilities,
            tint: const Color(0xFFFFF0E4),
            badgeColor: const Color(0xFF8A5A1E),
            icon: Icons.assignment_turned_in_outlined,
            savedResourceIds: savedResourceIds,
            onToggleSaved: onToggleSaved,
          );
          if (constraints.maxWidth < 720) {
            return Column(
              children: [
                rightsPanel,
                const SizedBox(height: 12),
                responsibilitiesPanel,
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: rightsPanel),
              const SizedBox(width: 14),
              Expanded(child: responsibilitiesPanel),
            ],
          );
        },
      ),
    ],
  );
}

class _ComparisonPanel extends StatelessWidget {
  const _ComparisonPanel({
    required this.badge,
    required this.resources,
    required this.tint,
    required this.badgeColor,
    required this.icon,
    required this.savedResourceIds,
    required this.onToggleSaved,
  });
  final String badge;
  final List<AwarenessResource> resources;
  final Color tint;
  final Color badgeColor;
  final IconData icon;
  final Set<String> savedResourceIds;
  final ValueChanged<String> onToggleSaved;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: badgeColor),
              const SizedBox(width: 9),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  badge,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          for (final resource in resources)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Icon(Icons.circle, size: 7, color: badgeColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${resource.title}: ${resource.summary}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(height: 1.45),
                    ),
                  ),
                  _BookmarkButton(
                    resourceId: resource.id,
                    isSaved: savedResourceIds.contains(resource.id),
                    onPressed: () => onToggleSaved(resource.id),
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _ResourceCategorySection extends StatelessWidget {
  const _ResourceCategorySection({
    required this.category,
    required this.resources,
    required this.savedResourceIds,
    required this.onToggleSaved,
  });
  final AwarenessResourceCategory category;
  final List<AwarenessResource> resources;
  final Set<String> savedResourceIds;
  final ValueChanged<String> onToggleSaved;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              _categoryIcon(category),
              size: 19,
              color: const Color(0xFF416B57),
            ),
            const SizedBox(width: 9),
            Text(
              category.label,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            Text(
              '${resources.length}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        if (resources.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No resources in this category yet.'),
            ),
          )
        else if (category == AwarenessResourceCategory.definitions)
          _DefinitionsGlossary(
            resources: resources,
            savedResourceIds: savedResourceIds,
            onToggleSaved: onToggleSaved,
          )
        else if (category == AwarenessResourceCategory.guidance)
          _GuidanceChecklistSection(
            resources: resources,
            savedResourceIds: savedResourceIds,
            onToggleSaved: onToggleSaved,
          )
        else
          ...resources.map(
            (resource) => _ResourceCard(
              key: ValueKey(resource.id),
              resource: resource,
              isSaved: savedResourceIds.contains(resource.id),
              onToggleSaved: () => onToggleSaved(resource.id),
            ),
          ),
      ],
    ),
  );

  IconData _categoryIcon(AwarenessResourceCategory category) =>
      switch (category) {
        AwarenessResourceCategory.definitions => Icons.menu_book_outlined,
        AwarenessResourceCategory.rights => Icons.verified_user_outlined,
        AwarenessResourceCategory.responsibilities =>
          Icons.assignment_turned_in_outlined,
        AwarenessResourceCategory.guidance => Icons.lightbulb_outline_rounded,
      };
}

class _DefinitionsGlossary extends StatefulWidget {
  const _DefinitionsGlossary({
    required this.resources,
    required this.savedResourceIds,
    required this.onToggleSaved,
  });
  final List<AwarenessResource> resources;
  final Set<String> savedResourceIds;
  final ValueChanged<String> onToggleSaved;

  @override
  State<_DefinitionsGlossary> createState() => _DefinitionsGlossaryState();
}

class _DefinitionsGlossaryState extends State<_DefinitionsGlossary> {
  final _searchController = TextEditingController();
  final _letterKeys = <String, GlobalKey>{};
  String _query = '';
  String? _selectedLetter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _jumpTo(String letter) async {
    if (_selectedLetter != null || _query.isNotEmpty) {
      setState(() {
        _selectedLetter = null;
        _query = '';
        _searchController.clear();
      });
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    final target = _letterKeys[letter]?.currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 250),
        alignment: .08,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final letters =
        widget.resources
            .map((resource) => resource.title[0].toUpperCase())
            .toSet()
            .toList()
          ..sort();
    final filtered =
        widget.resources.where((resource) {
          final matchesLetter =
              _selectedLetter == null ||
              resource.title.toUpperCase().startsWith(_selectedLetter!);
          final searchable =
              '${resource.title} ${resource.summary} ${resource.detailedExplanation} ${resource.tags.join(' ')}'
                  .toLowerCase();
          return matchesLetter &&
              searchable.contains(_query.toLowerCase().trim());
        }).toList()..sort(
          (first, second) =>
              first.title.toLowerCase().compareTo(second.title.toLowerCase()),
        );
    final grouped = <String, List<AwarenessResource>>{};
    for (final resource in filtered) {
      final letter = resource.title[0].toUpperCase();
      grouped.putIfAbsent(letter, () => []).add(resource);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Definitions glossary',
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Search a term, filter by its first letter, or use Quick jump to browse alphabetically.',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final filter = InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Filter alphabetically',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedLetter ?? '',
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('All letters'),
                    ),
                    ...letters.map(
                      (letter) =>
                          DropdownMenuItem(value: letter, child: Text(letter)),
                    ),
                  ],
                  onChanged: (value) => setState(
                    () => _selectedLetter = value == null || value.isEmpty
                        ? null
                        : value,
                  ),
                ),
              ),
            );
            final search = TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                labelText: 'Search glossary',
                hintText: 'Try "status" or "priority"',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () => setState(() {
                          _query = '';
                          _searchController.clear();
                        }),
                        icon: const Icon(Icons.close),
                        tooltip: 'Clear search',
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            );
            if (constraints.maxWidth < 540) {
              return Column(
                children: [search, const SizedBox(height: 10), filter],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: search),
                const SizedBox(width: 12),
                SizedBox(width: 170, child: filter),
              ],
            );
          },
        ),
        const SizedBox(height: 15),
        Text(
          'Quick jump',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        Wrap(
          spacing: 7,
          runSpacing: 4,
          children: letters
              .map(
                (letter) => ActionChip(
                  label: Text(letter),
                  tooltip: 'Jump to $letter',
                  onPressed: () => _jumpTo(letter),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        if (grouped.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No glossary terms match this search.'),
            ),
          )
        else
          ...grouped.entries.map(
            (entry) => Padding(
              key: _letterKeys.putIfAbsent(entry.key, () => GlobalKey()),
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 6, 2, 4),
                    child: Text(
                      entry.key,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  ...entry.value.map(
                    (resource) => _ResourceCard(
                      key: ValueKey(resource.id),
                      resource: resource,
                      isSaved: widget.savedResourceIds.contains(resource.id),
                      onToggleSaved: () => widget.onToggleSaved(resource.id),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BookmarkButton extends StatelessWidget {
  const _BookmarkButton({
    required this.resourceId,
    required this.isSaved,
    required this.onPressed,
  });

  final String resourceId;
  final bool isSaved;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: ValueKey('bookmark-$resourceId'),
      tooltip: isSaved ? 'Remove saved resource' : 'Save resource',
      onPressed: onPressed,
      icon: Icon(
        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
      ),
      color: isSaved ? const Color(0xFF416B57) : null,
    );
  }
}

class _EmptySavedResources extends StatelessWidget {
  const _EmptySavedResources();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      key: const ValueKey('empty-saved-resources'),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.bookmark_border_rounded,
                size: 32,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 8),
              Text(
                'No saved resources yet',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Bookmark a resource from any category to find it here quickly.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResourceCard extends StatelessWidget {
  const _ResourceCard({
    super.key,
    required this.resource,
    required this.isSaved,
    required this.onToggleSaved,
  });
  final AwarenessResource resource;
  final bool isSaved;
  final VoidCallback onToggleSaved;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final updated =
        '${resource.lastUpdated.year}-${resource.lastUpdated.month.toString().padLeft(2, '0')}-${resource.lastUpdated.day.toString().padLeft(2, '0')}';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 8, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      resource.title,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                _BookmarkButton(
                  resourceId: resource.id,
                  isSaved: isSaved,
                  onPressed: onToggleSaved,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            child: Text(
              resource.summary,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.5),
            ),
          ),
          ExpansionTile(
            title: const Text('Detailed explanation'),
            childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  resource.detailedExplanation,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(height: 1.55),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: resource.tags
                      .map((tag) => Chip(label: Text(tag)))
                      .toList(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Last updated $updated',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
