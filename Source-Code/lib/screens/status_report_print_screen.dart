import 'package:material_ui/material_ui.dart';

import '../models/tracker_record.dart';
import '../services/report_file_saver.dart';
import '../services/status_report_exporter.dart';

class StatusReportPrintScreen extends StatefulWidget {
  const StatusReportPrintScreen({
    super.key,
    required this.records,
    required this.rangeLabel,
    required this.generatedAt,
  });

  final List<TrackerRecord> records;
  final String rangeLabel;
  final DateTime generatedAt;

  @override
  State<StatusReportPrintScreen> createState() =>
      _StatusReportPrintScreenState();
}

class _StatusReportPrintScreenState extends State<StatusReportPrintScreen> {
  bool _printing = false;

  Future<void> _printReport() async {
    if (_printing) return;
    setState(() => _printing = true);
    await WidgetsBinding.instance.endOfFrame;
    await printCurrentView();
    if (mounted) setState(() => _printing = false);
  }

  @override
  Widget build(BuildContext context) {
    final summary = StatusReportSummary.fromRecords(widget.records);
    final records = [...widget.records]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF416B57),
        brightness: Brightness.light,
      ),
      child: Scaffold(
        key: const ValueKey('status-report-print-screen'),
        backgroundColor: const Color(0xFFF1F4F0),
        body: SafeArea(
          child: Column(
            children: [
              if (!_printing)
                _PreviewToolbar(
                  onBack: () => Navigator.of(context).maybePop(),
                  onPrint: _printReport,
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 980),
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(28),
                        child: _ReportDocument(
                          summary: summary,
                          records: records,
                          rangeLabel: widget.rangeLabel,
                          generatedAt: widget.generatedAt,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewToolbar extends StatelessWidget {
  const _PreviewToolbar({required this.onBack, required this.onPrint});

  final VoidCallback onBack;
  final VoidCallback onPrint;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          TextButton.icon(
            key: const ValueKey('status-report-back'),
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Back'),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Print preview',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          FilledButton.icon(
            key: const ValueKey('status-report-print'),
            onPressed: onPrint,
            icon: const Icon(Icons.print_outlined),
            label: const Text('Print'),
          ),
        ],
      ),
    );
  }
}

class _ReportDocument extends StatelessWidget {
  const _ReportDocument({
    required this.summary,
    required this.records,
    required this.rangeLabel,
    required this.generatedAt,
  });

  final StatusReportSummary summary;
  final List<TrackerRecord> records;
  final String rangeLabel;
  final DateTime generatedAt;

  @override
  Widget build(BuildContext context) {
    final categoryCounts = summary.categoryCounts;
    final extraCategories =
        categoryCounts.keys
            .where((category) => !trackerRecordCategories.contains(category))
            .toList()
          ..sort();
    final categoryOrder = [...trackerRecordCategories, ...extraCategories];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TRACKIVA',
                    style: TextStyle(
                      color: Color(0xFF416B57),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Status Report',
                    style: TextStyle(
                      color: Color(0xFF1F2A24),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                const Text(
                  'Generated',
                  style: TextStyle(
                    color: Color(0xFF66736B),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _formatReportDateTime(generatedAt),
                  style: const TextStyle(
                    color: Color(0xFF1F2A24),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5EF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.date_range_outlined,
                size: 18,
                color: Color(0xFF416B57),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Timeframe: $rangeLabel',
                  style: const TextStyle(
                    color: Color(0xFF1F2A24),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${records.length} ${records.length == 1 ? 'record' : 'records'}',
                style: const TextStyle(
                  color: Color(0xFF66736B),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const _ReportSectionTitle('Summary'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _ReportMetric(
              label: 'Total records',
              value: '${summary.totalRecords}',
            ),
            _ReportMetric(
              label: 'Active records',
              value: '${summary.activeRecords}',
            ),
            _ReportMetric(
              label: 'Archived records',
              value: '${summary.archivedRecords}',
            ),
            _ReportMetric(
              label: 'Completed records',
              value: '${summary.completedRecords}',
            ),
            _ReportMetric(
              label: 'Completion',
              value: '${summary.completionPercent}%',
            ),
          ],
        ),
        const SizedBox(height: 24),
        _ReportTable(
          key: const ValueKey('report-status-table'),
          title: 'Status breakdown',
          columns: const ['Status', 'Count', 'Share'],
          columnWidths: const {
            0: FlexColumnWidth(2.4),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1),
          },
          rows: [
            for (final status in TrackerRecordStatus.values)
              [
                status.label,
                '${summary.statusCounts[status] ?? 0}',
                '${_sharePercent(summary.statusCounts[status] ?? 0, summary.totalRecords)}%',
              ],
          ],
        ),
        const SizedBox(height: 24),
        _ReportTable(
          key: const ValueKey('report-category-table'),
          title: 'Category breakdown',
          columns: const ['Category', 'Count', 'Share'],
          columnWidths: const {
            0: FlexColumnWidth(2.4),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1),
          },
          rows: [
            for (final category in categoryOrder)
              if ((categoryCounts[category] ?? 0) > 0)
                [
                  category,
                  '${categoryCounts[category]}',
                  '${_sharePercent(categoryCounts[category]!, summary.totalRecords)}%',
                ],
          ],
          emptyMessage: 'No category data is available for this timeframe.',
        ),
        const SizedBox(height: 24),
        _ReportTable(
          key: const ValueKey('report-records-table'),
          title: 'Tracker records',
          columns: const [
            'Title',
            'Category',
            'Status',
            'Priority',
            'Updated',
            'Archived',
          ],
          columnWidths: const {
            0: FlexColumnWidth(2.4),
            1: FlexColumnWidth(1.25),
            2: FlexColumnWidth(1.15),
            3: FlexColumnWidth(1),
            4: FlexColumnWidth(1.35),
            5: FlexColumnWidth(0.9),
          },
          rows: [
            for (final record in records)
              [
                record.title,
                record.category,
                record.status.label,
                record.priority.label,
                _formatReportDate(record.updatedAt),
                record.isArchived ? 'Yes' : 'No',
              ],
          ],
          emptyMessage: 'No tracker records in this timeframe.',
        ),
        const SizedBox(height: 26),
        const Divider(color: Color(0xFFDDE3DC)),
        const SizedBox(height: 8),
        const Text(
          'Generated locally from your Trackiva tracker records.',
          style: TextStyle(color: Color(0xFF66736B), fontSize: 11),
        ),
      ],
    );
  }
}

class _ReportSectionTitle extends StatelessWidget {
  const _ReportSectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF1F2A24),
        fontSize: 15,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 148),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFDDE3DC)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF66736B),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1F2A24),
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportTable extends StatelessWidget {
  const _ReportTable({
    super.key,
    required this.title,
    required this.columns,
    required this.rows,
    required this.columnWidths,
    this.emptyMessage,
  });

  final String title;
  final List<String> columns;
  final List<List<String>> rows;
  final Map<int, TableColumnWidth> columnWidths;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ReportSectionTitle(title),
        const SizedBox(height: 9),
        if (rows.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F6),
              border: Border.all(color: const Color(0xFFDDE3DC)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              emptyMessage ?? 'No data is available for this timeframe.',
              style: const TextStyle(color: Color(0xFF66736B), fontSize: 13),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFDDE3DC)),
              borderRadius: BorderRadius.circular(8),
            ),
            clipBehavior: Clip.antiAlias,
            child: Table(
              border: const TableBorder(
                horizontalInside: BorderSide(color: Color(0xFFE7ECE6)),
              ),
              defaultVerticalAlignment: TableCellVerticalAlignment.top,
              columnWidths: columnWidths,
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFF1F5EF)),
                  children: [
                    for (final column in columns)
                      _ReportCell(column, isHeader: true),
                  ],
                ),
                for (final row in rows)
                  TableRow(
                    children: [
                      for (var index = 0; index < columns.length; index++)
                        _ReportCell(index < row.length ? row[index] : ''),
                    ],
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ReportCell extends StatelessWidget {
  const _ReportCell(this.value, {this.isHeader = false});

  final String value;
  final bool isHeader;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(
        value,
        style: TextStyle(
          color: isHeader ? const Color(0xFF416B57) : const Color(0xFF1F2A24),
          fontSize: isHeader ? 11.5 : 12.5,
          fontWeight: isHeader ? FontWeight.w800 : FontWeight.w500,
          height: 1.3,
        ),
      ),
    );
  }
}

int _sharePercent(int count, int total) =>
    total == 0 ? 0 : (count / total * 100).round();

String _formatReportDate(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

String _formatReportDateTime(DateTime date) {
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final period = date.hour >= 12 ? 'PM' : 'AM';
  return '${_formatReportDate(date)} $hour:$minute $period';
}
