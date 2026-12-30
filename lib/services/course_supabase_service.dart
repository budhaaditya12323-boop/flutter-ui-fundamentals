import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/course.dart';
import 'course_data_source.dart';

class CourseSupabaseService implements CourseDataSource {
  final _supabase = Supabase.instance.client;

  // ===== Tahap 12: SELECT =====
  @override
  Future<List<Course>> getCourses() async {
    final data = await _supabase.from('courses').select().order('id');

    return (data as List)
        .map((e) => Course.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ===== Tahap 13: INSERT =====
  @override
  Future<Course> createCourse(Course course) async {
    final row = await _supabase
        .from('courses')
        .insert(course.toJson())
        .select()
        .single();

    return Course.fromJson(row);
  }

  // ===== Tahap 14: UPDATE =====
  @override
  Future<void> updateCourse(int id, Course course) async {
    await _supabase.from('courses').update(course.toJson()).eq('id', id);
  }

  // ===== Tahap 15: DELETE =====
  @override
  Future<void> deleteCourse(int id) async {
    await _supabase.from('courses').delete().eq('id', id);
  }
}
