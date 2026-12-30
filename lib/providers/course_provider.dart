import 'package:flutter/material.dart';

import '../models/course.dart';
import '../repositories/course_repository.dart';

class CourseProvider extends ChangeNotifier {
  final CourseRepository repository;

  CourseProvider(this.repository);

  // ===== State fields =====
  List<Course> courses = [];
  bool isLoading = false;
  String? error;

  // ===== Derived state (memudahkan UI) =====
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
    // Cegah double request jika sedang loading
    if (isLoading) return;

    isLoading = true;
    error = null;
    notifyListeners();

    try {
      courses = await repository.getCourses();
    } catch (e) {
      // Simpan pesan error yang ramah (bukan stack trace mentah)
      error = _parseError(e);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Helper: ubah exception menjadi pesan yang layak ditampilkan
  String _parseError(Object e) {
    final msg = e.toString();
    // Contoh: "Exception: SocketException: Failed host lookup..."
    if (msg.contains('SocketException') || msg.contains('Failed host lookup')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
    if (msg.contains('TimeoutException')) {
      return 'Koneksi ke server terlalu lama. Silakan coba lagi.';
    }
    return 'Terjadi kesalahan saat memuat data. Silakan coba lagi.';
  }
}
