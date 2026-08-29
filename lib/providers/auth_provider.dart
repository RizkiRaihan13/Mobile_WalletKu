import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_colors.dart';
import '../data/database/database_helper.dart';
import '../data/models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  static const String _prefActiveUserId = 'active_user_id';
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  UserModel? _currentUser;
  bool _isLoading = true;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    initAuth();
  }

  Future<void> initAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUserId = prefs.getString(_prefActiveUserId);

      if (savedUserId != null && savedUserId.isNotEmpty) {
        final user = await _dbHelper.getUserById(savedUserId);
        if (user != null) {
          _currentUser = user;
        } else {
          await prefs.remove(_prefActiveUserId);
        }
      }
    } catch (e) {
      debugPrint('Error initializing auth: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Register a new user account.
  /// Returns null on success, or an error message string if failed.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.toLowerCase().trim();
    final cleanPassword = password.trim();

    if (cleanName.length < 2) {
      return 'Nama lengkap minimal 2 karakter';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(cleanEmail)) {
      return 'Format email tidak valid';
    }

    if (cleanPassword.length < 6) {
      return 'Kata sandi minimal 6 karakter';
    }

    try {
      // Check if email already registered
      final existing = await _dbHelper.getUserByEmail(cleanEmail);
      if (existing != null) {
        return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
      }

      // Pick avatar color from category palette based on name hash
      final palette = AppColors.categoryPalette;
      final colorIndex = cleanName.hashCode.abs() % palette.length;
      final avatarColor = palette[colorIndex].value;

      final newUser = UserModel(
        id: const Uuid().v4(),
        name: cleanName,
        email: cleanEmail,
        passwordHash: UserModel.hashPassword(cleanPassword),
        avatarColor: avatarColor,
        createdAt: DateTime.now(),
      );

      await _dbHelper.insertUser(newUser);
      // Seed default categories for this specific user
      await _dbHelper.seedDefaultCategoriesForUser(newUser.id);

      return null;
    } catch (e) {
      debugPrint('Error during registration: $e');
      return 'Gagal mendaftar: ${e.toString()}';
    }
  }

  /// Login with email and password.
  /// Returns null on success, or an error message string if failed.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.toLowerCase().trim();
    final cleanPassword = password.trim();

    if (cleanEmail.isEmpty) {
      return 'Masukkan alamat email Anda';
    }
    if (cleanPassword.isEmpty) {
      return 'Masukkan kata sandi Anda';
    }

    try {
      final user = await _dbHelper.getUserByEmail(cleanEmail);
      if (user == null) {
        return 'Email belum terdaftar. Silakan buat akun baru terlebih dahulu.';
      }

      final hash = UserModel.hashPassword(cleanPassword);
      if (user.passwordHash != hash) {
        return 'Kata sandi yang Anda masukkan salah. Silakan coba lagi.';
      }

      // Persist session
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefActiveUserId, user.id);

      _currentUser = user;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Error during login: $e');
      return 'Gagal masuk: ${e.toString()}';
    }
  }

  /// Logout current user.
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefActiveUserId);
    } catch (e) {
      debugPrint('Error during logout: $e');
    } finally {
      _currentUser = null;
      notifyListeners();
    }
  }

  /// Update user profile name and/or password.
  Future<String?> updateProfile({
    required String name,
    String? currentPassword,
    String? newPassword,
  }) async {
    if (_currentUser == null) return 'Tidak ada sesi aktif';

    final cleanName = name.trim();
    if (cleanName.length < 2) {
      return 'Nama lengkap minimal 2 karakter';
    }

    String passwordHash = _currentUser!.passwordHash;

    if (newPassword != null && newPassword.trim().isNotEmpty) {
      if (currentPassword == null || currentPassword.trim().isEmpty) {
        return 'Masukkan kata sandi lama untuk mengubah kata sandi';
      }
      final currentHash = UserModel.hashPassword(currentPassword.trim());
      if (_currentUser!.passwordHash != currentHash) {
        return 'Kata sandi lama salah';
      }
      if (newPassword.trim().length < 6) {
        return 'Kata sandi baru minimal 6 karakter';
      }
      passwordHash = UserModel.hashPassword(newPassword.trim());
    }

    try {
      final updatedUser = _currentUser!.copyWith(
        name: cleanName,
        passwordHash: passwordHash,
      );

      await _dbHelper.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return 'Gagal memperbarui profil: ${e.toString()}';
    }
  }
}
