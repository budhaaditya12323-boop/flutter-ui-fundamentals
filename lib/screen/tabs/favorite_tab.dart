import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/course_provider.dart';
import '../../widgets/course_card.dart';

class FavoritesPage extends StatelessWidget {
  final String nama;
  final String nim;

  const FavoritesPage({super.key, required this.nama, required this.nim});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Courses'), centerTitle: true),
      body: Consumer<CourseProvider>(
        builder: (context, provider, child) {
          final favoriteCourses = provider.courses
              .where((course) => provider.isFavorite(course.code))
              .toList();

          // Identitas sekali di atas (tugas: Nama & NIM terlihat jelas)
          final header = Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              '$nama - $nim',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          );

          if (favoriteCourses.isEmpty) {
            return Column(
              children: [
                Padding(padding: const EdgeInsets.all(16), child: header),
                const Expanded(
                  child: Center(
                    child: Text('Belum ada course yang di-favorite.'),
                  ),
                ),
              ],
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favoriteCourses.length + 1, // +1 untuk header
            itemBuilder: (context, index) {
              if (index == 0) {
                return header;
              }
              final course = favoriteCourses[index - 1];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CourseCard(course: course, nama: nama, nim: nim),
              );
            },
          );
        },
      ),
    );
  }
}
