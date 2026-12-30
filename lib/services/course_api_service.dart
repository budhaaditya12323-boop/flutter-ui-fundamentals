import 'dart:convert';

import '../models/course.dart';

import 'package:http/http.dart' as http;

class CourseApiService {
  static const String _apiUrl = 'https://course-api-pearl.vercel.app/courses';

  Future<List<Course>> fetchCourses() async {
    final response = await http.get(Uri.parse(_apiUrl));

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((json) => Course.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('HTTP ${response.statusCode}: gagal memuat course');
    }
  }

  Future<Course> createCourse(Course course) async {
    final response = await http.post(
      Uri.parse(_apiUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Course.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }

    throw Exception('HTTP ${response.statusCode}: gagal membuat course');
  }

  Future<void> updateCourse(int id, Course course) async {
    final response = await http.put(
      Uri.parse('$_apiUrl/$id'), // ← endpoint sama + /{id}
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(course.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}: gagal memperbarui course');
    }
  }

  Future<void> deleteCourse(int id) async {
    final response = await http.delete(Uri.parse('$_apiUrl/$id'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}: gagal menghapus course');
    }
  }
}
