import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/quiz_history_controller.dart';
import '../models/quiz_result_model.dart';

class QuizHistoryScreen extends StatelessWidget {
  const QuizHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QuizHistoryController());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Riwayat Kuis',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: false,
        backgroundColor: Colors.deepPurple,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'clear') {
                _showClearAllDialog(controller);
              } else if (value == 'stats') {
                _showStatisticsDialog(controller);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'stats',
                child: Row(
                  children: [
                    Icon(Icons.analytics, size: 20),
                    SizedBox(width: 12),
                    Text('Statistik'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: Colors.red, size: 20),
                    SizedBox(width: 12),
                    Text('Hapus Semua', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.quizHistory.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.history, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'Belum ada riwayat kuis',
                  style: TextStyle(fontSize: 18, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selesaikan kuis untuk melihat riwayat',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            _buildCategoryFilter(controller),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.filteredHistory.length,
                itemBuilder: (context, index) {
                  final result = controller.filteredHistory[index];
                  return _buildQuizResultCard(result, controller, context);
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildCategoryFilter(QuizHistoryController controller) {
    return Obx(() {
      final categories = controller.availableCategories;

      if (categories.length <= 1) return const SizedBox.shrink();

      return Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.deepPurple.shade50,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = controller.selectedCategory.value == category;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (selected) {
                  controller.filterByCategory(category);
                },
                selectedColor: Colors.deepPurple,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _buildQuizResultCard(
    QuizResultModel result,
    QuizHistoryController controller,
    BuildContext context,
  ) {
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
    final isPassed = result.isPassed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _showDetailDialog(result, controller, context),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isPassed
                    ? [Colors.green.shade50, Colors.green.shade100]
                    : [Colors.red.shade50, Colors.red.shade100],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isPassed ? Colors.green.shade200 : Colors.red.shade200,
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isPassed ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        isPassed ? Icons.check_circle : Icons.cancel,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.categoryName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            dateFormat.format(result.completedAt),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isPassed ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Text(
                            result.grade,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${result.percentage.toStringAsFixed(0)}%',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(
                        'Skor',
                        '${result.score}/${result.totalQuestions}',
                        Icons.star,
                        Colors.amber,
                      ),
                      _buildStatItem(
                        'Benar',
                        '${result.correctAnswers}',
                        Icons.check,
                        Colors.green,
                      ),
                      _buildStatItem(
                        'Salah',
                        '${result.wrongAnswers}',
                        Icons.close,
                        Colors.red,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  void _showDetailDialog(
    QuizResultModel result,
    QuizHistoryController controller,
    BuildContext context,
  ) {
    final dateFormat = DateFormat('dd MMMM yyyy, HH:mm', 'id_ID');
    final isPassed = result.isPassed;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isPassed ? Colors.green.shade100 : Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isPassed ? Icons.check_circle : Icons.cancel,
                color: isPassed ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(child: Text('Detail Hasil Kuis')),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Kategori', result.categoryName, Icons.category),
              _buildDetailRow(
                'Tanggal',
                dateFormat.format(result.completedAt),
                Icons.calendar_today,
              ),
              const Divider(height: 24),
              _buildDetailRow(
                'Total Pertanyaan',
                '${result.totalQuestions}',
                Icons.quiz,
              ),
              _buildDetailRow(
                'Jawaban Benar',
                '${result.correctAnswers}',
                Icons.check_circle,
                color: Colors.green,
              ),
              _buildDetailRow(
                'Jawaban Salah',
                '${result.wrongAnswers}',
                Icons.cancel,
                color: Colors.red,
              ),
              const Divider(height: 24),
              _buildDetailRow(
                'Skor Akhir',
                '${result.score}/${result.totalQuestions}',
                Icons.star,
                color: Colors.amber,
              ),
              _buildDetailRow(
                'Persentase',
                '${result.percentage.toStringAsFixed(1)}%',
                Icons.percent,
              ),
              _buildDetailRow(
                'Grade',
                result.grade,
                Icons.grade,
                color: isPassed ? Colors.green : Colors.red,
              ),
              _buildDetailRow(
                'Status',
                isPassed ? 'Lulus' : 'Tidak Lulus',
                isPassed ? Icons.thumb_up : Icons.thumb_down,
                color: isPassed ? Colors.green : Colors.red,
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              Get.back();
              _showDeleteConfirmation(result.id, controller);
            },
            icon: const Icon(Icons.delete, color: Colors.red),
            label: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    String label,
    String value,
    IconData icon, {
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color ?? Colors.deepPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String id, QuizHistoryController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Hasil Kuis?'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus hasil kuis ini? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.deleteQuizResult(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(QuizHistoryController controller) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus semua riwayat kuis? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.clearAllHistory();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus Semua'),
          ),
        ],
      ),
    );
  }

  void _showStatisticsDialog(QuizHistoryController controller) {
    Get.dialog(
      Obx(() {
        final stats = controller.statistics;

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.analytics, color: Colors.deepPurple),
              ),
              const SizedBox(width: 12),
              const Text('Statistik Kuis'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildStatCard(
                  'Total Kuis',
                  '${stats['totalQuizzes'] ?? 0}',
                  Icons.quiz,
                  Colors.blue,
                ),
                _buildStatCard(
                  'Rata-rata Skor',
                  '${(stats['averageScore'] ?? 0.0).toStringAsFixed(1)}%',
                  Icons.trending_up,
                  Colors.purple,
                ),
                _buildStatCard(
                  'Lulus',
                  '${stats['totalPassed'] ?? 0}',
                  Icons.check_circle,
                  Colors.green,
                ),
                _buildStatCard(
                  'Tidak Lulus',
                  '${stats['totalFailed'] ?? 0}',
                  Icons.cancel,
                  Colors.red,
                ),
                _buildStatCard(
                  'Skor Terbaik',
                  '${(stats['bestScore'] ?? 0.0).toStringAsFixed(1)}%',
                  Icons.star,
                  Colors.amber,
                ),
                _buildStatCard(
                  'Skor Terburuk',
                  '${(stats['worstScore'] ?? 0.0).toStringAsFixed(1)}%',
                  Icons.trending_down,
                  Colors.orange,
                ),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Tutup'),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
