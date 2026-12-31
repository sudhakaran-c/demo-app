import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';
import 'record_badges.dart';

Future<TrackerRecord?> showQuickUpdateRecordDialog(
  BuildContext context, {
  required TrackerRecord record,
}) =>
    showDialog<TrackerRecord>(
      context: context,
      builder: (_) => QuickUpdateRecordDialog(record: record),
    );

class QuickUpdateRecordDialog extends StatefulWidget {
  const QuickUpdateRecordDialog({super.key, required this.record});

  final TrackerRecord record;

  @override
  State<QuickUpdateRecordDialog> createState() => _QuickUpdateRecordDialogState();
}

class _QuickUpdateRecordDialogState extends State<QuickUpdateRecordDialog> {
  final _noteController = TextEditingController();
  late TrackerRecordStatus _status;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _status = widget.record.status;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final note = _noteController.text.trim();
    if (_status == widget.record.status && note.isEmpty) {
      setState(() => _errorText = 'Choose a new status or add a progress note');
      return;
    }
    Navigator.of(context).pop(
      widget.record.applyStatusUpdate(status: _status, progressNote: note),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Dialog(
      key: const ValueKey('quick-update-dialog'),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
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
                  child: Icon(Icons.bolt_rounded, color: colors.onSecondaryContainer),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      'Quick Update',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Change status and log a progress note.',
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
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    widget.record.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  RecordStatusPill(status: widget.record.status),
                ]),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<TrackerRecordStatus>(
                key: const ValueKey('quick-update-status'),
                initialValue: _status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'New status'),
                items: [
                  for (final status in TrackerRecordStatus.values)
                    DropdownMenuItem<TrackerRecordStatus>(value: status, child: Text(status.label)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _status = value;
                      _errorText = null;
                    });
                  }
                },
              ),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('quick-update-note'),
                controller: _noteController,
                minLines: 2,
                maxLines: 4,
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
                decoration: InputDecoration(
                  labelText: 'Progress note (optional)',
                  hintText: 'What changed or what should happen next?',
                  alignLabelWithHint: true,
                  errorText: _errorText,
                ),
              ),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                TextButton(
                  key: const ValueKey('quick-update-cancel'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  key: const ValueKey('quick-update-save'),
                  onPressed: _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Save update'),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
