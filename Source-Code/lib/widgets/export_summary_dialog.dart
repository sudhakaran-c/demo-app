import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';
import '../screens/status_report_print_screen.dart';
import '../services/report_file_saver.dart';
import '../services/status_report_exporter.dart';

Future<void> showExportSummaryDialog(
  BuildContext context, {
  required List<TrackerRecord> records,
  required String rangeLabel,
  required DateTime generatedAt,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final fileStamp = _formatFileStamp(generatedAt);

  Future<void> downloadReport({
    required String formatLabel,
    required String fileName,
    required String content,
    required String mimeType,
  }) async {
    await saveTextReport(
      fileName: fileName,
      content: content,
      mimeType: mimeType,
    );
    if (!navigator.mounted) return;
    navigator.pop();
    if (!messenger.mounted) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(content: Text('$formatLabel report downloaded')),
    );
  }

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final colors = Theme.of(dialogContext).colorScheme;
      return AlertDialog(
        key: const ValueKey('export-summary-dialog'),
        title: const Text('Export Summary'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose how to export your current status summary and tracker records.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                _ExportOption(
                  key: const ValueKey('export-json-option'),
                  icon: Icons.data_object_rounded,
                  title: 'JSON',
                  subtitle:
                      'Download summary metrics and full tracker records.',
                  onTap: () => downloadReport(
                    formatLabel: 'JSON',
                    fileName: 'trackiva-status-summary-$fileStamp.json',
                    content: buildStatusSummaryJson(
                      records: records,
                      rangeLabel: rangeLabel,
                      generatedAt: generatedAt,
                    ),
                    mimeType: 'application/json;charset=utf-8',
                  ),
                ),
                const SizedBox(height: 10),
                _ExportOption(
                  key: const ValueKey('export-csv-option'),
                  icon: Icons.table_chart_outlined,
                  title: 'CSV',
                  subtitle: 'Download a spreadsheet-friendly tracker table.',
                  onTap: () => downloadReport(
                    formatLabel: 'CSV',
                    fileName: 'trackiva-tracker-records-$fileStamp.csv',
                    content: buildTrackerRecordsCsv(records),
                    mimeType: 'text/csv;charset=utf-8',
                  ),
                ),
                const SizedBox(height: 10),
                _ExportOption(
                  key: const ValueKey('export-print-option'),
                  icon: Icons.print_outlined,
                  title: 'Print-friendly view',
                  subtitle: 'Open a clean report with neatly formatted tables.',
                  onTap: () {
                    navigator.pop();
                    navigator.push(
                      MaterialPageRoute<void>(
                        builder: (_) => StatusReportPrintScreen(
                          records: records,
                          rangeLabel: rangeLabel,
                          generatedAt: generatedAt,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('export-summary-cancel'),
            onPressed: () => navigator.pop(),
            child: const Text('Cancel'),
          ),
        ],
      );
    },
  );
}

class _ExportOption extends StatelessWidget {
  const _ExportOption({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: ListTile(
        leading: Icon(icon, color: colors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

String _formatFileStamp(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';
