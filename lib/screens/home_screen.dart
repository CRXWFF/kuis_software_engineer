import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {
        'name': 'Linux',
        'icon': Icons.terminal,
        'color': Colors.orange,
        'category': 'Linux',
      },
      {
        'name': 'DevOps',
        'icon': Icons.settings_suggest,
        'color': Colors.blue,
        'category': 'DevOps',
      },
      {
        'name': 'Networking',
        'icon': Icons.router,
        'color': Colors.green,
        'category': 'Networking',
      },
      {
        'name': 'PHP',
        'icon': Icons.code,
        'color': Colors.purple,
        'category': 'Code',
      },
      {
        'name': 'JavaScript',
        'icon': Icons.javascript,
        'color': Colors.yellow,
        'category': 'Code',
      },
      {
        'name': 'Python',
        'icon': Icons.settings_input_component,
        'color': Colors.teal,
        'category': 'Code',
      },
      {
        'name': 'Cloud',
        'icon': Icons.cloud,
        'color': Colors.lightBlue,
        'category': 'Cloud',
      },
      {
        'name': 'Docker',
        'icon': Icons.developer_board,
        'color': Colors.cyan,
        'category': 'Docker',
      },
      {
        'name': 'Kubernetes',
        'icon': Icons.dynamic_feed,
        'color': Colors.indigo,
        'category': 'Kubernetes',
      },
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            centerTitle: true,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: const Text(
                'Kuis Software Engineer',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black45,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.deepPurple.shade800,
                      Colors.deepPurple.shade400,
                      Colors.purple.shade300,
                    ],
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.quiz, size: 80, color: Colors.white24),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final category = categories[index];
                return _buildQuizCard(
                  context,
                  name: category['name'] as String,
                  icon: category['icon'] as IconData,
                  color: category['color'] as Color,
                  category: category['category'] as String,
                  index: index,
                );
              }, childCount: categories.length),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizCard(
    BuildContext context, {
    required String name,
    required IconData icon,
    required Color color,
    required String category,
    required int index,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {
            Get.to(
              () => QuizScreen(category: category, categoryName: name),
              transition: Transition.rightToLeftWithFade,
              duration: const Duration(milliseconds: 300),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withValues(alpha: 0.8),
                  color.withValues(alpha: 0.6),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -20,
                  top: -20,
                  child: Icon(
                    icon,
                    size: 140,
                    color: Colors.white.withValues(alpha: 0.2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, size: 32, color: Colors.white),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Text(
                            'Mulai Kuis',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: color,
                            ),
                          ),
                        ],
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
}
