import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/course.dart';
import 'course_data_source.dart';

class CourseApiService implements CourseDataSource {
  final String apiBaseUrl;

  CourseApiService(this.apiBaseUrl);

  // Endpoint = "$apiBaseUrl/courses"
  String get _coursesUrl => '$apiBaseUrl/courses';

  @override
  Future<List<Course>> getCourses() async {
    final response = await http.get(Uri.parse(_coursesUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((json) => Course.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    throw Exception('HTTP ${response.statusCode}: gagal memuat course');
  }

  @override
  Future<Course> createCourse(Course course) async {
    final response = await http.post(
      Uri.parse(_coursesUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Course.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('HTTP ${response.statusCode}: gagal membuat course');
  }

  @override
  Future<void> updateCourse(int id, Course course) async {
    final response = await http.put(
      Uri.parse('$_coursesUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}: gagal memperbarui course');
    }
  }

  @override
  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$_coursesUrl/$id'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}: gagal menghapus course');
    }
  }
}
