import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import 'course_data_source.dart';

class CourseSupabaseService implements CourseDataSource {
  final _supabase = Supabase.instance.client;

  @override
  Future<List<Course>> getCourses() async {
    // Diisi di Tahap 12
    throw UnimplementedError();
  }

  @override
  Future<Course> createCourse(Course course) async {
    throw UnimplementedError();
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteCourse(int id) async {
    throw UnimplementedError();
  }
}
