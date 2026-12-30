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
}
