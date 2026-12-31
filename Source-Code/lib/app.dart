import 'package:material_ui/material_ui.dart';

import 'models/task.dart';
import 'models/tracker_record.dart';
import 'screens/awareness_guide_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/status_summary_screen.dart';
import 'screens/tasks_screen.dart';
import 'services/sample_data_service.dart';
import 'services/saved_resource_repository.dart';
import 'services/task_repository.dart';
import 'services/tracker_record_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/create_record_dialog.dart';
import 'widgets/quick_update_dialog.dart';
import 'widgets/record_detail_dialog.dart';
import 'widgets/trackiva_brand.dart';

const _destinations = [
  (
    label: 'Dashboard',
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard_rounded,
  ),
  (
    label: 'Awareness Guide',
    icon: Icons.menu_book_outlined,
    selectedIcon: Icons.menu_book_rounded,
  ),
  (
    label: 'My Tracker',
    icon: Icons.checklist_rounded,
    selectedIcon: Icons.checklist_rounded,
  ),
  (
    label: 'Status Summary',
    icon: Icons.analytics_outlined,
    selectedIcon: Icons.analytics_rounded,
  ),
];

class TrackivaApp extends StatefulWidget {
  const TrackivaApp({super.key});

  @override
  State<TrackivaApp> createState() => _TrackivaAppState();
}

class _TrackivaAppState extends State<TrackivaApp> {
  final _repository = TaskRepository();
  final _recordRepository = TrackerRecordRepository();
  final _bookmarkRepository = SavedResourceRepository();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  List<TrackivaTask> _tasks = [];
  List<TrackerRecord> _records = [];
  bool _loading = true;
  int _selectedIndex = 0;
  int _dataVersion = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await _repository.loadTasks();
    final records = await _recordRepository.loadRecords();
    if (mounted) {
      setState(() {
        _tasks = tasks;
        _records = records;
        _loading = false;
      });
    }
  }

  Future<void> _saveTasks() => _repository.saveTasks(_tasks);

  Future<void> _saveRecords() => _recordRepository.saveRecords(_records);

  Future<void> _loadSampleData() async {
    final now = DateTime.now();
    final sampleRecords = SampleDataService.createSampleRecords(now: now);
    final existingIds = _records.map((record) => record.id).toSet();
    final mergedRecords = [
      ..._records,
      ...sampleRecords.where((record) => !existingIds.contains(record.id)),
    ];
    final existingBookmarks = await _bookmarkRepository.loadSavedResourceIds();
    final mergedBookmarks = {
      ...existingBookmarks,
      ...SampleDataService.savedResourceIds,
    };
    final tasks = _tasks.isEmpty
        ? _repository.createStarterTasks(now: now)
        : _tasks;
    try {
      await _bookmarkRepository.saveResourceIds(mergedBookmarks);
      await _recordRepository.saveRecords(mergedRecords);
      if (_tasks.isEmpty) await _repository.saveTasks(tasks);
    } catch (_) {
      if (!mounted) return;
      _messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Sample data could not be saved. Try again.'),
          ),
        );
      return;
    }
    if (!mounted) return;
    setState(() {
      _records = mergedRecords;
      _tasks = tasks;
      _dataVersion++;
      _selectedIndex = 2;
    });
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Sample data loaded. Explore your tracker records.'),
        ),
      );
  }

  void _selectDestination(int index) => setState(() => _selectedIndex = index);

  void _updateTask(TrackivaTask updated) {
    setState(
      () => _tasks = _tasks
          .map((task) => task.id == updated.id ? updated : task)
          .toList(),
    );
    _saveTasks();
  }

  Future<void> _createRecord({bool firstRecord = false}) async {
    final record = await showCreateRecordDialog(context);
    if (record == null || !mounted) return;
    setState(() {
      _records = [record, ..._records];
      if (firstRecord) _selectedIndex = 2;
    });
    await _saveRecords();
    if (!mounted) return;
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Record "${record.title}" created')),
      );
  }

  Future<void> _openRecord(TrackerRecord record) =>
      showTrackerRecordDetailDialog(
        context,
        record: record,
        onRecordUpdated: _updateRecord,
        onRecordDeleted: _deleteRecord,
      );

  Future<void> _updateRecord(TrackerRecord updated) async {
    final index = _records.indexWhere((record) => record.id == updated.id);
    if (index == -1) return;
    final previous = _records[index];
    final records = [..._records];
    records[index] = updated;
    setState(() => _records = records);
    await _saveRecords();
    if (!mounted) return;
    final message = previous.isArchived != updated.isArchived
        ? 'Record "${updated.title}" ${updated.isArchived ? 'archived' : 'restored'}'
        : 'Record "${updated.title}" updated';
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _deleteRecord(TrackerRecord record) async {
    final index = _records.indexWhere((item) => item.id == record.id);
    if (index == -1) return;
    final records = [..._records];
    records.removeAt(index);
    setState(() => _records = records);
    await _saveRecords();
    if (!mounted) return;
    _messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Record "${record.title}" deleted')),
      );
  }

  Future<void> _quickUpdateRecord(TrackerRecord record) async {
    final updated = await showQuickUpdateRecordDialog(context, record: record);
    if (updated == null || !mounted) return;
    await _updateRecord(updated);
  }

  Future<void> _addTask({bool firstRecord = false}) async {
    final titleController = TextEditingController();
    final projectController = TextEditingController(text: 'Website redesign');
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<TrackivaTask>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          firstRecord ? 'Create your first tracker record' : 'Create a task',
        ),
        content: Form(
          key: formKey,
          child: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: firstRecord
                        ? 'What would you like to track?'
                        : 'Task name',
                    hintText: 'What needs to get done?',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a task name'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: projectController,
                  decoration: const InputDecoration(labelText: 'Project'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                dialogContext,
                TrackivaTask(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  title: titleController.text.trim(),
                  project: projectController.text.trim().isEmpty
                      ? 'Personal'
                      : projectController.text.trim(),
                  dueDate: DateTime.now().add(const Duration(days: 1)),
                ),
              );
            },
            child: Text(firstRecord ? 'Create record' : 'Create task'),
          ),
        ],
      ),
    );
    titleController.dispose();
    projectController.dispose();
    if (result != null && mounted) {
      setState(() {
        _tasks = [result, ..._tasks];
        if (firstRecord) _selectedIndex = 2;
      });
      await _saveTasks();
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Trackiva',
    debugShowCheckedModeBanner: false,
    scaffoldMessengerKey: _messengerKey,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    home: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        final pages = [
          DashboardScreen(
            tasks: _tasks,
            onStatusChanged: _updateTask,
            onAddTask: () => _createRecord(firstRecord: true),
            onExploreDefinitions: () => _selectDestination(1),
            onLoadSampleData: _loadSampleData,
          ),
          AwarenessGuideScreen(key: ValueKey('awareness-guide-$_dataVersion')),
          TasksScreen(
            tasks: _tasks,
            records: _records,
            onStatusChanged: _updateTask,
            onAddTask: () => _addTask(),
            onAddRecord: () => _createRecord(),
            onRecordSelected: (record) => _openRecord(record),
            onQuickUpdate: (record) => _quickUpdateRecord(record),
          ),
          StatusSummaryScreen(records: _records, tasks: _tasks),
        ];
        final body = _loading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(index: _selectedIndex, children: pages);
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (wide)
                  _Sidebar(
                    selectedIndex: _selectedIndex,
                    onSelected: _selectDestination,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      _TopBar(
                        pageTitle: _destinations[_selectedIndex].label,
                        showPageTitle: wide,
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectDestination,
                  labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
                  destinations: _destinations
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.icon),
                          selectedIcon: Icon(item.selectedIcon),
                          label: item.label,
                        ),
                      )
                      .toList(),
                ),
        );
      },
    ),
  );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selectedIndex, required this.onSelected});
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      child: Container(
        width: 238,
        decoration: BoxDecoration(
          border: Border(
            right: BorderSide(
              color: colors.outlineVariant.withValues(alpha: .5),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(19, 24, 16, 10),
              child: Text(
                'WORKSPACE',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            for (var index = 0; index < _destinations.length; index++)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 2,
                ),
                child: ListTile(
                  dense: true,
                  selected: index == selectedIndex,
                  selectedColor: colors.onSecondaryContainer,
                  selectedTileColor: colors.secondaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                  leading: Icon(
                    index == selectedIndex
                        ? _destinations[index].selectedIcon
                        : _destinations[index].icon,
                    size: 20,
                  ),
                  title: Text(
                    _destinations[index].label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () => onSelected(index),
                ),
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Card(
                color: colors.surfaceContainerLow,
                child: const ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFFDCE8DF),
                    child: Text(
                      'A',
                      style: TextStyle(
                        color: Color(0xFF315C48),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  title: Text(
                    'Alex Morgan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    'Personal workspace',
                    style: TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.pageTitle, required this.showPageTitle});
  final String pageTitle;
  final bool showPageTitle;

  @override
  Widget build(BuildContext context) => Container(
    height: 68,
    padding: const EdgeInsets.symmetric(horizontal: 22),
    decoration: BoxDecoration(
      border: Border(
        bottom: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant
              .withValues(alpha: .45),
        ),
      ),
    ),
    child: LayoutBuilder(
      builder: (context, constraints) => Row(
        children: [
          const TrackivaBrand(compact: true),
          if (showPageTitle && constraints.maxWidth >= 450) ...[
            const SizedBox(width: 18),
            Container(
              width: 1,
              height: 24,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Text(
                pageTitle,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ] else
            const Spacer(),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 7),
          const CircleAvatar(
            radius: 16,
            backgroundColor: Color(0xFFDCE8DF),
            child: Text(
              'A',
              style: TextStyle(
                color: Color(0xFF315C48),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
