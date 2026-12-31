import 'package:material_ui/material_ui.dart';

import '../models/task.dart';
import '../models/tracker_record.dart';
import '../widgets/record_card.dart';
import '../widgets/task_tile.dart';

enum RecordSortOption {
  newestUpdated('Newest updated'),
  oldestUpdated('Oldest updated'),
  alphabetical('Title A-Z'),
  reverseAlphabetical('Title Z-A');

  const RecordSortOption(this.label);

  final String label;
}

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    required this.tasks,
    required this.records,
    required this.onStatusChanged,
    required this.onAddTask,
    required this.onAddRecord,
    required this.onRecordSelected,
    required this.onQuickUpdate,
  });

  final List<TrackivaTask> tasks;
  final List<TrackerRecord> records;
  final ValueChanged<TrackivaTask> onStatusChanged;
  final VoidCallback onAddTask;
  final VoidCallback onAddRecord;
  final ValueChanged<TrackerRecord> onRecordSelected;
  final ValueChanged<TrackerRecord> onQuickUpdate;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  static const _allValue = '__all__';

  final _searchController = TextEditingController();
  String _query = '';
  String? _categoryFilter;
  TrackerRecordStatus? _statusFilter;
  TrackerRecordPriority? _priorityFilter;
  RecordSortOption _sort = RecordSortOption.newestUpdated;
  bool _showArchived = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _query.trim().isNotEmpty ||
      _categoryFilter != null ||
      _statusFilter != null ||
      _priorityFilter != null;

  int get _activeCount =>
      widget.records.where((record) => !record.isArchived).length;

  int get _archivedCount =>
      widget.records.where((record) => record.isArchived).length;

  List<TrackerRecord> get _baseRecords => widget.records
      .where((record) => _showArchived ? record.isArchived : !record.isArchived)
      .toList();

  List<TrackerRecord> get _visibleRecords {
    final query = _query.trim().toLowerCase();
    final matches = _baseRecords.where((record) {
      if (_categoryFilter != null && record.category != _categoryFilter) {
        return false;
      }
      if (_statusFilter != null && record.status != _statusFilter) {
        return false;
      }
      if (_priorityFilter != null && record.priority != _priorityFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      final searchableText = [
        record.title,
        record.category,
        record.description,
        ...record.updateHistory.map((entry) => entry.note),
      ].join(' ').toLowerCase();
      return searchableText.contains(query);
    }).toList();

    switch (_sort) {
      case RecordSortOption.newestUpdated:
        matches.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case RecordSortOption.oldestUpdated:
        matches.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case RecordSortOption.alphabetical:
        matches.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case RecordSortOption.reverseAlphabetical:
        matches.sort(
          (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
        );
        break;
    }
    return matches;
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _categoryFilter = null;
      _statusFilter = null;
      _priorityFilter = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final baseRecords = _baseRecords;
    final visibleRecords = _visibleRecords;
    final baseCount = _showArchived ? _archivedCount : _activeCount;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final heading = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Tracker',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 5),
                Text(
                  'Keep the next step in sight.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            );
            final actions = Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: widget.onAddTask,
                  icon: const Icon(Icons.add_task_rounded),
                  label: const Text('New task'),
                ),
                FilledButton.icon(
                  onPressed: widget.onAddRecord,
                  icon: const Icon(Icons.add),
                  label: const Text('New record'),
                ),
              ],
            );
            if (constraints.maxWidth < 520) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [heading, const SizedBox(height: 14), actions],
              );
            }
            return Row(
              children: [
                Expanded(child: heading),
                actions,
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        if (widget.records.isNotEmpty) ...[
          _buildToolbar(context),
          const SizedBox(height: 22),
        ],
        Row(
          children: [
            Text(
              _showArchived ? 'Archived records' : 'Awareness records',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                _hasActiveFilters
                    ? '${visibleRecords.length} of $baseCount'
                    : '$baseCount',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (widget.records.isEmpty)
          _buildEmptyRecords(context)
        else if (baseRecords.isEmpty)
          _showArchived
              ? _buildEmptyArchived(context)
              : _buildEmptyActive(context)
        else if (visibleRecords.isEmpty)
          _buildNoMatches(context)
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 3
                  : constraints.maxWidth >= 660
                  ? 2
                  : 1;
              const spacing = 14.0;
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final record in visibleRecords)
                    SizedBox(
                      width: width,
                      child: TrackerRecordCard(
                        record: record,
                        onTap: () => widget.onRecordSelected(record),
                        onQuickUpdate: () => widget.onQuickUpdate(record),
                      ),
                    ),
                ],
              );
            },
          ),
        const SizedBox(height: 26),
        Text(
          'Tasks',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: widget.tasks.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No tasks yet. Add one to get started.'),
                    ),
                  )
                : Column(
                    children: widget.tasks
                        .map(
                          (task) => TaskTile(
                            task: task,
                            onStatusChanged: (status) => widget.onStatusChanged(
                              task.copyWith(status: status),
                            ),
                          ),
                        )
                        .toList(),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildToolbar(BuildContext context) {
    final categories = <String>{
      ...trackerRecordCategories,
      ...widget.records.map((record) => record.category),
    }.toList()..sort();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final searchWidth = constraints.maxWidth < 300
                ? constraints.maxWidth
                : 300.0;
            final controlWidth = constraints.maxWidth < 180
                ? constraints.maxWidth
                : 180.0;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilterChip(
                  key: const ValueKey('record-archived-toggle'),
                  selected: _showArchived,
                  onSelected: (value) => setState(() => _showArchived = value),
                  avatar: Icon(
                    _showArchived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    size: 18,
                  ),
                  label: const Text('Show archived'),
                ),
                SizedBox(
                  width: searchWidth,
                  child: TextField(
                    key: const ValueKey('record-search-field'),
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      labelText: 'Search records',
                      hintText: 'Keyword, title, or note',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                  ),
                ),
                SizedBox(
                  key: const ValueKey('record-category-filter'),
                  width: controlWidth,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(
                      'record-category-${_categoryFilter ?? _allValue}',
                    ),
                    initialValue: _categoryFilter ?? _allValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: _allValue,
                        child: Text('All categories'),
                      ),
                      for (final category in categories)
                        DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _categoryFilter = value == null || value == _allValue
                          ? null
                          : value;
                    }),
                  ),
                ),
                SizedBox(
                  key: const ValueKey('record-status-filter'),
                  width: controlWidth,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(
                      'record-status-${_statusFilter?.name ?? _allValue}',
                    ),
                    initialValue: _statusFilter?.name ?? _allValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: _allValue,
                        child: Text('All statuses'),
                      ),
                      for (final status in TrackerRecordStatus.values)
                        DropdownMenuItem<String>(
                          value: status.name,
                          child: Text(status.label),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _statusFilter = value == null || value == _allValue
                          ? null
                          : TrackerRecordStatus.parse(value);
                    }),
                  ),
                ),
                SizedBox(
                  key: const ValueKey('record-priority-filter'),
                  width: controlWidth,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(
                      'record-priority-${_priorityFilter?.name ?? _allValue}',
                    ),
                    initialValue: _priorityFilter?.name ?? _allValue,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: _allValue,
                        child: Text('All priorities'),
                      ),
                      for (final priority in TrackerRecordPriority.values)
                        DropdownMenuItem<String>(
                          value: priority.name,
                          child: Text(priority.label),
                        ),
                    ],
                    onChanged: (value) => setState(() {
                      _priorityFilter = value == null || value == _allValue
                          ? null
                          : TrackerRecordPriority.parse(value);
                    }),
                  ),
                ),
                SizedBox(
                  key: const ValueKey('record-sort-dropdown'),
                  width: controlWidth,
                  child: DropdownButtonFormField<RecordSortOption>(
                    key: ValueKey('record-sort-${_sort.name}'),
                    initialValue: _sort,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Sort by'),
                    items: [
                      for (final option in RecordSortOption.values)
                        DropdownMenuItem<RecordSortOption>(
                          value: option,
                          child: Text(option.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _sort = value);
                    },
                  ),
                ),
                if (_hasActiveFilters)
                  TextButton.icon(
                    key: const ValueKey('record-clear-filters'),
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('Clear filters'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyRecords(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 34,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'No tracker records yet',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Create your first record to see its status and updates here.',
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

  Widget _buildEmptyActive(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.inbox_outlined,
                size: 34,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'No active tracker records',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Use the archived toggle to view records you have archived.',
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

  Widget _buildEmptyArchived(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.archive_outlined,
                size: 34,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'No archived records yet',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Archived records will appear here so your active list stays clear.',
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

  Widget _buildNoMatches(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 34,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(height: 10),
              Text(
                'No records match your search or filters',
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                'Try a different keyword or clear the filters to see every record.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const ValueKey('record-empty-clear-filters'),
                onPressed: _clearFilters,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Clear search and filters'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
