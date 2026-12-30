import 'package:flutter/material.dart';

// I PUTU BUDHA ADITYA - 2415051006
import 'services/course_api_service.dart';
import 'repositories/course_repository.dart';

import 'package:provider/provider.dart';

import 'providers/course_provider.dart';
import 'my_app.dart';

void main() {
  final courseService = CourseApiService();
  final courseRepository = CourseRepository(courseService);

  // tidak bisa menggunakan context di sini karena ini adalah fungsi main, bukan widget. Jadi kita tidak bisa memanggil context.read<CourseProvider>() di sini.
  // context.read<CourseProvider>();
  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(courseRepository)..loadCourses(),
      child: const MyApp(),
    ),
  );
}
