import 'package:flutter/material.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  // ===== State fields =====
  List<Course> courses = [];
  bool isLoading = false;
  bool isSaving = false; // ← TAHAP 6 (tugas 37)
  String? error;

  // ===== Derived state =====
  bool get isEmpty => !isLoading && error == null && courses.isEmpty;
  bool get hasError => error != null;

  // ===== Favorites =====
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

  // ===== Load courses =====
  Future<void> loadCourses() async {
    if (isLoading) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
    } catch (e) {
      error = _parseError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ===== TAHAP 6: Create course (POST) =====
  Future<bool> createCourse(Course course) async {
    if (isSaving) return false; // cegah submit ganda

    isSaving = true;
    notifyListeners();

    try {
      await repository.createCourse(course);
      // Refresh list setelah berhasil (ganti isi, bukan menambah manual)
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

  // Helper: ubah exception menjadi pesan yang layak ditampilkan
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

  Future<bool> updateCourse(int id, Course course) async {
    if (isSaving) return false; // guard submit ganda (tugas 44)

    isSaving = true;
    notifyListeners();

    try {
      await repository.updateCourse(id, course);
      await loadCourses(); // refresh list (tugas 45)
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
    if (isSaving) return false; // guard submit ganda

    isSaving = true;
    notifyListeners();

    try {
      // Cari course dulu untuk tahu code-nya (kunci favorites)
      final target = courses.firstWhere(
        (c) => c.id == id,
        orElse: () => throw StateError('Course tidak ditemukan'),
      );

      await repository.deleteCourse(id);

      // Tugas 51: hapus dari favorites jika ada
      _favorites.remove(target.code);

      // Tugas 49: refresh list (ganti isi, bukan remove manual)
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
}
