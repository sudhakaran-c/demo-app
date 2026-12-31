import 'package:material_ui/material_ui.dart';

import 'models/task.dart';
import 'screens/dashboard_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/tasks_screen.dart';
import 'services/task_repository.dart';
import 'theme/app_theme.dart';

class TrackivaApp extends StatefulWidget {
  const TrackivaApp({super.key});

  @override
  State<TrackivaApp> createState() => _TrackivaAppState();
}

class _TrackivaAppState extends State<TrackivaApp> {
  final _repository = TaskRepository();
  List<TrackivaTask> _tasks = [];
  bool _loading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final tasks = await _repository.loadTasks();
    if (mounted) setState(() { _tasks = tasks; _loading = false; });
  }

  Future<void> _saveTasks() => _repository.saveTasks(_tasks);

  void _updateTask(TrackivaTask updated) {
    setState(() => _tasks = _tasks.map((task) => task.id == updated.id ? updated : task).toList());
    _saveTasks();
  }

  Future<void> _addTask() async {
    final titleController = TextEditingController();
    final projectController = TextEditingController(text: 'Website redesign');
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<TrackivaTask>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Create a task'),
        content: Form(key: formKey, child: SizedBox(width: 380, child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(controller: titleController, autofocus: true, decoration: const InputDecoration(labelText: 'Task name', hintText: 'What needs to get done?'), validator: (value) => value == null || value.trim().isEmpty ? 'Enter a task name' : null),
          const SizedBox(height: 12),
          TextFormField(controller: projectController, decoration: const InputDecoration(labelText: 'Project')),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(onPressed: () {
            if (!formKey.currentState!.validate()) return;
            Navigator.pop(dialogContext, TrackivaTask(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              title: titleController.text.trim(),
              project: projectController.text.trim().isEmpty ? 'Personal' : projectController.text.trim(),
              dueDate: DateTime.now().add(const Duration(days: 1)),
            ));
          }, child: const Text('Create task')),
        ],
      ),
    );
    titleController.dispose();
    projectController.dispose();
    if (result != null && mounted) {
      setState(() => _tasks = [result, ..._tasks]);
      await _saveTasks();
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Trackiva',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          final destinations = const [
            (label: 'Overview', icon: Icons.space_dashboard_outlined, selected: Icons.space_dashboard_rounded),
            (label: 'My tasks', icon: Icons.checklist_rounded, selected: Icons.checklist_rounded),
            (label: 'Projects', icon: Icons.folder_outlined, selected: Icons.folder_rounded),
          ];
          final pages = [
            DashboardScreen(tasks: _tasks, onStatusChanged: _updateTask, onAddTask: _addTask),
            TasksScreen(tasks: _tasks, onStatusChanged: _updateTask, onAddTask: _addTask),
            ProjectsScreen(tasks: _tasks),
          ];
          final body = _loading
              ? const Center(child: CircularProgressIndicator())
              : IndexedStack(index: _selectedIndex, children: pages);
          return Scaffold(
            body: SafeArea(child: Row(children: [
              if (wide) _Sidebar(selectedIndex: _selectedIndex, onSelected: (index) => setState(() => _selectedIndex = index)),
              Expanded(child: Column(children: [
                if (wide) const _TopBar() else _CompactHeader(),
                Expanded(child: body),
              ])),
            ])),
            bottomNavigationBar: wide ? null : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) => setState(() => _selectedIndex = index),
              destinations: destinations.map((item) => NavigationDestination(icon: Icon(item.icon), selectedIcon: Icon(item.selected), label: item.label)).toList(),
            ),
          );
        }),
      );
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selectedIndex, required this.onSelected});
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const items = [
      (label: 'Overview', icon: Icons.space_dashboard_outlined, selected: Icons.space_dashboard_rounded),
      (label: 'My tasks', icon: Icons.checklist_rounded, selected: Icons.checklist_rounded),
      (label: 'Projects', icon: Icons.folder_outlined, selected: Icons.folder_rounded),
    ];
    return Container(
      width: 238,
      decoration: BoxDecoration(color: colors.surface, border: Border(right: BorderSide(color: colors.outlineVariant.withValues(alpha: .5)))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.fromLTRB(23, 25, 18, 31), child: Row(children: [
          Container(width: 35, height: 35, decoration: BoxDecoration(color: const Color(0xFF416B57), borderRadius: BorderRadius.circular(11)), child: const Icon(Icons.route_rounded, color: Colors.white, size: 21)),
          const SizedBox(width: 10),
          Text('trackiva', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.5)),
        ])),
        Padding(padding: const EdgeInsets.fromLTRB(19, 0, 16, 8), child: Text('WORKSPACE', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant, letterSpacing: 1.2, fontWeight: FontWeight.w700))),
        for (var index = 0; index < items.length; index++)
          Padding(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 2), child: ListTile(
            dense: true,
            selected: index == selectedIndex,
            selectedColor: const Color(0xFF315C48),
            selectedTileColor: const Color(0xFFE8F0EB),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
            leading: Icon(index == selectedIndex ? items[index].selected : items[index].icon, size: 20),
            title: Text(items[index].label, style: const TextStyle(fontWeight: FontWeight.w600)),
            onTap: () => onSelected(index),
          )),
        const Spacer(),
        Padding(padding: const EdgeInsets.all(15), child: Card(color: colors.surfaceContainerLow, child: const ListTile(
          leading: CircleAvatar(backgroundColor: Color(0xFFDCE8DF), child: Text('A', style: TextStyle(color: Color(0xFF315C48), fontWeight: FontWeight.w700))),
          title: Text('Alex Morgan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
          subtitle: Text('Personal workspace', style: TextStyle(fontSize: 11)),
        ))),
      ]),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();
  @override
  Widget build(BuildContext context) => Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: 26),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: .45)))),
        child: Row(children: [
          Icon(Icons.search, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Text('Search anything...', style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const Spacer(),
          IconButton(tooltip: 'Notifications', onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
          const SizedBox(width: 8),
          const CircleAvatar(radius: 16, backgroundColor: Color(0xFFDCE8DF), child: Text('A', style: TextStyle(color: Color(0xFF315C48), fontSize: 12, fontWeight: FontWeight.w700))),
        ]),
      );
}

class _CompactHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 8),
        child: Row(children: [
          Container(width: 32, height: 32, decoration: BoxDecoration(color: const Color(0xFF416B57), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.route_rounded, color: Colors.white, size: 19)),
          const SizedBox(width: 9),
          Text('trackiva', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded)),
        ]),
      );
}
