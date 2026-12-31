import 'dart:convert';

import '../models/tracker_record.dart';

class StatusReportSummary {
  const StatusReportSummary({
    required this.totalRecords,
    required this.activeRecords,
    required this.archivedRecords,
    required this.completedRecords,
    required this.statusCounts,
    required this.categoryCounts,
  });

  factory StatusReportSummary.fromRecords(List<TrackerRecord> records) {
    final statusCounts = {
      for (final status in TrackerRecordStatus.values) status: 0,
    };
    final categoryCounts = <String, int>{};
    var archived = 0;
    for (final record in records) {
      statusCounts[record.status] = (statusCounts[record.status] ?? 0) + 1;
      categoryCounts.update(
        record.category,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
      if (record.isArchived) archived++;
    }
    final completed = statusCounts[TrackerRecordStatus.completed] ?? 0;
    return StatusReportSummary(
      totalRecords: records.length,
      activeRecords: records.length - archived,
      archivedRecords: archived,
      completedRecords: completed,
      statusCounts: statusCounts,
      categoryCounts: categoryCounts,
    );
  }

  final int totalRecords;
  final int activeRecords;
  final int archivedRecords;
  final int completedRecords;
  final Map<TrackerRecordStatus, int> statusCounts;
  final Map<String, int> categoryCounts;

  int get completionPercent =>
      totalRecords == 0 ? 0 : (completedRecords / totalRecords * 100).round();

  Map<String, Object?> toJson() => {
    'totalRecords': totalRecords,
    'activeRecords': activeRecords,
    'archivedRecords': archivedRecords,
    'completedRecords': completedRecords,
    'completionPercent': completionPercent,
    'statusCounts': {
      for (final status in TrackerRecordStatus.values)
        status.name: statusCounts[status] ?? 0,
    },
    'categoryCounts': categoryCounts,
  };
}

String buildStatusSummaryJson({
  required List<TrackerRecord> records,
  required String rangeLabel,
  DateTime? generatedAt,
}) {
  final timestamp = generatedAt ?? DateTime.now();
  final summary = StatusReportSummary.fromRecords(records);
  final payload = {
    'generatedAt': timestamp.toIso8601String(),
    'timeframe': rangeLabel,
    'summary': summary.toJson(),
    'records': records.map((record) => record.toJson()).toList(growable: false),
  };
  return const JsonEncoder.withIndent('  ').convert(payload);
}

String buildTrackerRecordsCsv(List<TrackerRecord> records) {
  final buffer = StringBuffer();
  final header = [
    'ID',
    'Title',
    'Category',
    'Status',
    'Priority',
    'Archived',
    'Description',
    'Created At',
    'Updated At',
    'Linked Resource IDs',
    'Update History',
  ];
  buffer.writeln(header.map(_csvEscape).join(','));
  for (final record in records) {
    final history = record.updateHistory
        .map((entry) {
          return [
            entry.createdAt.toIso8601String(),
            if (entry.previousStatus != null && entry.newStatus != null)
              '${entry.previousStatus!.label} -> ${entry.newStatus!.label}',
            if (entry.note.trim().isNotEmpty) entry.note.trim(),
          ].join(' ');
        })
        .join(' | ');
    final cells = [
      record.id,
      record.title,
      record.category,
      record.status.label,
      record.priority.label,
      record.isArchived ? 'Yes' : 'No',
      record.description,
      record.createdAt.toIso8601String(),
      record.updatedAt.toIso8601String(),
      record.linkedResourceIds.join('; '),
      history,
    ];
    buffer.writeln(cells.map(_csvEscape).join(','));
  }
  return buffer.toString().trimRight();
}

String _csvEscape(String value) {
  final escaped = value.replaceAll('"', '""');
  final needsQuotes =
      escaped.contains(',') ||
      escaped.contains('"') ||
      escaped.contains('\n') ||
      escaped.contains('\r');
  return needsQuotes ? '"$escaped"' : escaped;
}
