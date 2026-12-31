import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/tracker_record.dart';

class TrackerRecordRepository {
  static const _storageKey = 'trackiva.records.v1';

  Future<List<TrackerRecord>> loadRecords() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null) return const [];
    try {
      final values = jsonDecode(encoded) as List<dynamic>;
      return values
          .map((value) => TrackerRecord.fromJson(value as Map<String, dynamic>))
          .toList();
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> saveRecords(List<TrackerRecord> records) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(records.map((record) => record.toJson()).toList()),
    );
  }
}
