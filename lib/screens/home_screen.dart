import 'package:flutter/material.dart';
import '../widgets/quiz_card.dart';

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
                return buildQuizCard(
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
}
