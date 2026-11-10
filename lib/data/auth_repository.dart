import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_database.dart';
import 'default_categories.dart';

const String kSessionUserKey = 'session.user_id';

/// Autentikasi lokal (PRD §10) — data disimpan di perangkat.
class AuthRepository {
  AuthRepository(this._db);

  final AppDatabase _db;

  /// ID user login terakhir, `null` jika belum pernah login.
  Future<int?> restoreSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? id = prefs.getInt(kSessionUserKey);
    if (id == null) return null;
    final bool exists =
        await (_db.users.select()..where((u) => u.id.equals(id))).getSingleOrNull() !=
            null;
    if (!exists) {
      await prefs.remove(kSessionUserKey);
      return null;
    }
    return id;
  }

  Future<void> persistSession(int userId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(kSessionUserKey, userId);
  }

  Future<void> clearSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(kSessionUserKey);
  }

  String hashPassword(String password, {String? salt}) {
    final String s = salt ?? 'mahasiswaku';
    return sha256.convert(utf8.encode('$s::$password')).toString();
  }

  Future<User> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final String normalized = email.trim().toLowerCase();
    final User? existing = await (_db.users.select()
          ..where((u) => u.email.equals(normalized)))
        .getSingleOrNull();
    if (existing != null) {
      throw const AuthException('Email sudah terdaftar. Gunakan email lain.');
    }

    return _db.transaction(() async {
      final int id = await _db.into(_db.users).insert(
            UsersCompanion.insert(
              name: name.trim(),
              email: normalized,
              passwordHash: hashPassword(password),
            ),
          );
      await _seedForUser(id);
      await persistSession(id);
      return (_db.users.select()..where((u) => u.id.equals(id))).getSingle();
    });
  }

  Future<User> login({required String email, required String password}) async {
    final String normalized = email.trim().toLowerCase();
    final User? user = await (_db.users.select()
          ..where((u) => u.email.equals(normalized)))
        .getSingleOrNull();
    if (user == null) {
      throw const AuthException('Email belum terdaftar.');
    }
    if (user.passwordHash != hashPassword(password)) {
      throw const AuthException('Password salah. Coba lagi.');
    }
    await persistSession(user.id);
    return user;
  }

  /// Ganti password via verifikasi password lama (pengganti forgot-password
  /// untuk penyimpanan lokal).
  Future<void> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    final User user =
        await (_db.users.select()..where((u) => u.id.equals(userId))).getSingle();
    if (user.passwordHash != hashPassword(oldPassword)) {
      throw const AuthException('Password lama tidak sesuai.');
    }
    await (_db.users.update()
          ..where((u) => u.id.equals(userId)))
        .write(UsersCompanion(passwordHash: Value(hashPassword(newPassword))));
  }

  Future<void> markOnboarded(int userId) => (_db.users.update()
        ..where((u) => u.id.equals(userId)))
      .write(const UsersCompanion(onboarded: Value(true)));

  Future<void> updateName(int userId, String name) => (_db.users.update()
        ..where((u) => u.id.equals(userId)))
      .write(UsersCompanion(name: Value(name.trim())));

  Future<void> deleteAccount(int userId) async {
    await (_db.users.delete()..where((u) => u.id.equals(userId))).go();
  }

  /// Kategori default + akun "Tunai" untuk user baru (PRD §22, §45).
  Future<void> _seedForUser(int userId) async {
    for (final DefaultCategory c in kAllDefaultCategories) {
      await _db.into(_db.categories).insert(
            CategoriesCompanion.insert(
              userId: userId,
              name: c.name,
              type: c.type.value,
              icon: Value(c.icon),
              colorIndex: Value(c.colorIndex),
              isDefault: const Value(true),
            ),
          );
    }
    await _db.into(_db.accounts).insert(
          AccountsCompanion.insert(
            userId: userId,
            name: 'Tunai',
            type: const Value('CASH'),
            openingBalance: const Value(0),
          ),
        );
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}
