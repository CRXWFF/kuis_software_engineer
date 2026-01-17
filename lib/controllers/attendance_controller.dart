import 'package:get/get.dart';
import '../models/attendance_model.dart';
import '../services/storage_service.dart';

class AttendanceController extends GetxController {
  final StorageService _storageService = StorageService();

  final RxList<AttendanceModel> attendances = <AttendanceModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxInt currentPage = 0.obs;
  final int itemsPerPage = 10;

  @override
  void onInit() {
    super.onInit();
    loadAttendances();
  }

  Future<void> loadAttendances() async {
    isLoading.value = true;
    try {
      final data = await _storageService.getAttendances();
      attendances.value = data;
    } catch (e) {
      Get.snackbar('Error', 'Failed to load attendances: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addAttendance(DateTime date, String note) async {
    if (note.length > 100) {
      Get.snackbar('Error', 'Note cannot exceed 100 characters');
      return;
    }

    final attendance = AttendanceModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: date,
      note: note,
    );

    try {
      await _storageService.saveAttendance(attendance);
      await loadAttendances();
      Get.back();
      Get.snackbar('Success', 'Attendance saved successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to save attendance: $e');
    }
  }

  Future<void> deleteAttendance(String id) async {
    try {
      await _storageService.deleteAttendance(id);
      await loadAttendances();
      Get.snackbar('Success', 'Attendance deleted successfully');
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete attendance: $e');
    }
  }

  List<AttendanceModel> get paginatedAttendances {
    final start = currentPage.value * itemsPerPage;
    final end = (start + itemsPerPage).clamp(0, attendances.length);

    if (start >= attendances.length) return [];
    return attendances.sublist(start, end);
  }

  int get totalPages => (attendances.length / itemsPerPage).ceil();

  void nextPage() {
    if (currentPage.value < totalPages - 1) {
      currentPage.value++;
    }
  }

  void previousPage() {
    if (currentPage.value > 0) {
      currentPage.value--;
    }
  }
}
