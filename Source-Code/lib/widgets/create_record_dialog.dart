import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';

const trackerRecordCategories = <String>[
  'Definitions',
  'Rights',
  'Responsibilities',
  'Guidance',
];

Future<TrackerRecord?> showCreateRecordDialog(BuildContext context) =>
    showDialog<TrackerRecord>(
      context: context,
      builder: (_) => const CreateRecordDialog(),
    );

class CreateRecordDialog extends StatefulWidget {
  const CreateRecordDialog({super.key});

  @override
  State<CreateRecordDialog> createState() => _CreateRecordDialogState();
}

class _CreateRecordDialogState extends State<CreateRecordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();
  String? _category;
  TrackerRecordStatus _status = TrackerRecordStatus.notStarted;
  TrackerRecordPriority _priority = TrackerRecordPriority.medium;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final now = DateTime.now();
    var record = TrackerRecord(
      id: 'record-${now.microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category!,
      description: _descriptionController.text.trim(),
      status: _status,
      priority: _priority,
      createdAt: now,
      updatedAt: now,
    );
    final notes = _notesController.text.trim();
    if (notes.isNotEmpty) {
      record = record.addUpdateNote(note: notes, createdAt: now);
    }
    Navigator.of(context).pop(record);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.note_add_outlined, color: colors.onSecondaryContainer),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        'Create New Record',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Add an awareness tracker record to keep in view.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ]),
                const SizedBox(height: 18),
                TextFormField(
                  key: const ValueKey('create-record-title'),
                  controller: _titleController,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Title *',
                    hintText: 'What would you like to track?',
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey('create-record-description'),
                  controller: _descriptionController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description *',
                    hintText: 'Describe the record and why it matters',
                    alignLabelWithHint: true,
                  ),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter a description' : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: const ValueKey('create-record-category'),
                  initialValue: _category,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    hintText: 'Choose a category',
                  ),
                  items: trackerRecordCategories
                      .map((category) => DropdownMenuItem(value: category, child: Text(category)))
                      .toList(),
                  onChanged: (value) => setState(() => _category = value),
                  validator: (value) => value == null || value.isEmpty ? 'Select a category' : null,
                ),
                const SizedBox(height: 14),
                LayoutBuilder(builder: (context, constraints) {
                  final statusField = DropdownButtonFormField<TrackerRecordStatus>(
                    key: const ValueKey('create-record-status'),
                    initialValue: _status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Initial status'),
                    items: TrackerRecordStatus.values
                        .map((status) => DropdownMenuItem(value: status, child: Text(status.label)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _status = value);
                    },
                  );
                  final priorityField = DropdownButtonFormField<TrackerRecordPriority>(
                    key: const ValueKey('create-record-priority'),
                    initialValue: _priority,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: TrackerRecordPriority.values
                        .map((priority) => DropdownMenuItem(value: priority, child: Text(priority.label)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => _priority = value);
                    },
                  );
                  if (constraints.maxWidth < 380) {
                    return Column(children: [
                      statusField,
                      const SizedBox(height: 14),
                      priorityField,
                    ]);
                  }
                  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: statusField),
                    const SizedBox(width: 12),
                    Expanded(child: priorityField),
                  ]);
                }),
                const SizedBox(height: 14),
                TextFormField(
                  key: const ValueKey('create-record-notes'),
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Add the first update note for this record',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  TextButton(
                    key: const ValueKey('create-record-cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    key: const ValueKey('create-record-submit'),
                    onPressed: _submit,
                    icon: const Icon(Icons.add),
                    label: const Text('Create Record'),
                  ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
