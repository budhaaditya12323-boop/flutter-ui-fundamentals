import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/course_provider.dart';
import 'repositories/course_repository.dart';
import 'services/course_api_service.dart';
import 'my_app.dart';
import 'config/supabase_config.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'services/course_supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // base URL TANPA /courses
  // const apiBaseUrl = 'https://course-api-pearl.vercel.app';
  // final repository = CourseRepository(CourseApiService(apiBaseUrl));

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
  );
  final repository = CourseRepository(CourseSupabaseService());

  runApp(
    ChangeNotifierProvider(
      create: (_) => CourseProvider(repository)..loadCourses(),
      child: const MyApp(),
    ),
  );
}
