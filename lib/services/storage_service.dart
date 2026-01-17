import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/attendance_model.dart';

class StorageService {
  static const String _attendanceKey = 'attendances';

  // Batasan maksimal jumlah catatan yang disimpan untuk efisiensi memori
  static const int _maxAttendances = 100;

  // Batasan hari untuk auto-cleanup (hapus catatan lebih dari 365 hari)
  static const int _maxDaysToKeep = 365;

  Future<List<AttendanceModel>> getAttendances() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_attendanceKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> jsonList = json.decode(data);
      return jsonList.map((json) => AttendanceModel.fromJson(json)).toList();
    } catch (e) {
      // Jika data corrupt, return empty list dan clear storage
      await prefs.remove(_attendanceKey);
      return [];
    }
  }

  Future<void> saveAttendance(AttendanceModel attendance) async {
    final prefs = await SharedPreferences.getInstance();
    var attendances = await getAttendances();

    // Tambahkan attendance baru di awal
    attendances.insert(0, attendance);

    // Auto-cleanup: Hapus data yang lebih tua dari _maxDaysToKeep
    final cutoffDate = DateTime.now().subtract(Duration(days: _maxDaysToKeep));
    attendances.removeWhere((a) => a.date.isBefore(cutoffDate));

    // Batasi jumlah maksimal untuk efisiensi memori
    if (attendances.length > _maxAttendances) {
      attendances = attendances.sublist(0, _maxAttendances);
    }

    await _saveToPrefs(prefs, attendances);
  }

  Future<void> deleteAttendance(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final attendances = await getAttendances();
    attendances.removeWhere((a) => a.id == id);

    await _saveToPrefs(prefs, attendances);
  }

  // Method helper untuk save ke SharedPreferences
  Future<void> _saveToPrefs(
    SharedPreferences prefs,
    List<AttendanceModel> attendances,
  ) async {
    if (attendances.isEmpty) {
      await prefs.remove(_attendanceKey);
    } else {
      final String data = json.encode(
        attendances.map((a) => a.toJson()).toList(),
      );
      await prefs.setString(_attendanceKey, data);
    }
  }

  // Method untuk manual cleanup data lama
  Future<int> cleanupOldData({int? daysToKeep}) async {
    final days = daysToKeep ?? _maxDaysToKeep;
    final prefs = await SharedPreferences.getInstance();
    final attendances = await getAttendances();
    final initialCount = attendances.length;

    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    attendances.removeWhere((a) => a.date.isBefore(cutoffDate));

    await _saveToPrefs(prefs, attendances);
    return initialCount - attendances.length; // Return jumlah yang dihapus
  }

  // Method untuk clear semua data
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_attendanceKey);
  }

  // Method untuk mendapatkan ukuran storage (dalam bytes)
  Future<int> getStorageSize() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_attendanceKey);

    if (data == null || data.isEmpty) {
      return 0;
    }

    return utf8.encode(data).length;
  }

  // Method untuk mendapatkan info storage
  Future<Map<String, dynamic>> getStorageInfo() async {
    final attendances = await getAttendances();
    final size = await getStorageSize();

    return {
      'totalEntries': attendances.length,
      'sizeInBytes': size,
      'sizeInKB': (size / 1024).toStringAsFixed(2),
      'maxEntries': _maxAttendances,
      'oldestDate': attendances.isEmpty
          ? null
          : attendances.last.date.toIso8601String(),
      'newestDate': attendances.isEmpty
          ? null
          : attendances.first.date.toIso8601String(),
    };
  }
}
