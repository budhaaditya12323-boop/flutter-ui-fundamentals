import 'package:flutter/material.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  List<Course> courses = [];
  bool isLoading = false;
  bool isSaving = false;
  String? error;

  bool get isEmpty => !isLoading && error == null && courses.isEmpty;
  bool get hasError => error != null;

  final Set<String> _favorites = {};
  Set<String> get favorites => _favorites;
  bool isFavorite(String code) => _favorites.contains(code);

  void toggleFavorite(String code) {
    if (_favorites.contains(code)) {
      _favorites.remove(code);
    } else {
      _favorites.add(code);
    }
    notifyListeners();
  }

  Future<void> loadCourses() async {
    if (isLoading) return;
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
    } catch (e) {
      debugPrint('LOAD ERROR: $e');
      error = _parseError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCourse(Course course) async {
    if (isSaving) return false;
    isSaving = true;
    notifyListeners();
    try {
      await repository.createCourse(course);
      await loadCourses();
      return true;
    } catch (e) {
      error = _parseError(e);
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateCourse(int id, Course course) async {
    if (isSaving) return false;
    isSaving = true;
    notifyListeners();
    try {
      await repository.updateCourse(id, course);
      await loadCourses();
      return true;
    } catch (e) {
      error = _parseError(e);
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCourse(int id) async {
    if (isSaving) return false;
    isSaving = true;
    notifyListeners();
    try {
      final target = courses.firstWhere(
        (c) => c.id == id,
        orElse: () => throw StateError('Course tidak ditemukan'),
      );
      await repository.deleteCourse(id);
      _favorites.remove(target.code); // tugas 51
      await loadCourses();
      return true;
    } catch (e) {
      error = _parseError(e);
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }

  String _parseError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
    if (msg.contains('TimeoutException')) {
      return 'Koneksi ke server terlalu lama. Silakan coba lagi.';
    }
    if (msg.contains('HTTP 404')) {
      return 'Endpoint tidak ditemukan (404). Periksa URL API.';
    }
    if (msg.contains('HTTP 500')) {
      return 'Server sedang bermasalah (500). Coba beberapa saat lagi.';
    }
    return 'Terjadi kesalahan saat memuat data. Silakan coba lagi.';
  }
}
