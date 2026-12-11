import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

// ---------- Validasi input ----------

String? validasiNama(String? v) {
  final nama = (v ?? '').trim();
  if (nama.isEmpty) return 'Nama wajib diisi';
  if (nama.length < 3) return 'Nama minimal 3 karakter';
  return null;
}

String? validasiEmail(String? v) {
  final email = (v ?? '').trim();
  if (email.isEmpty) return 'Email wajib diisi';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
    return 'Format email tidak valid';
  }
  return null;
}

/// Untuk login: cukup wajib diisi, agar akun lama tetap bisa masuk.
String? validasiPasswordLogin(String? v) =>
    (v == null || v.isEmpty) ? 'Password wajib diisi' : null;

String? validasiPasswordDaftar(String? v) {
  if (v == null || v.isEmpty) return 'Password wajib diisi';
  if (v.length < 8) return 'Password minimal 8 karakter';
  if (!RegExp(r'[A-Za-z]').hasMatch(v) || !RegExp(r'[0-9]').hasMatch(v)) {
    return 'Password harus berisi huruf dan angka';
  }
  return null;
}

String? validasiKonfirmasi(String? v, String password) {
  if (v == null || v.isEmpty) return 'Konfirmasi password wajib diisi';
  if (v != password) return 'Konfirmasi password tidak sama';
  return null;
}

// ---------- Pesan error Firebase ----------

String pesanFirebase(FirebaseAuthException e) {
  switch (e.code) {
    case 'invalid-credential':
    case 'user-not-found':
    case 'wrong-password':
      return 'Email atau password salah';
    case 'email-already-in-use':
      return 'Email sudah terdaftar';
    case 'invalid-email':
      return 'Format email tidak valid';
    case 'weak-password':
      return 'Password terlalu lemah';
    case 'user-disabled':
      return 'Akun ini telah dinonaktifkan';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi nanti';
    case 'network-request-failed':
      return 'Tidak ada koneksi internet';
    case 'operation-not-allowed':
      return 'Login email/password belum diaktifkan di Firebase';
    default:
      return 'Terjadi kesalahan (${e.code})';
  }
}

// ---------- Login & register ----------

final ValueNotifier<bool> sedangDaftar = ValueNotifier<bool>(false);

/// Mengembalikan null jika berhasil, atau pesan error.
Future<String?> masuk(String email, String password) async {
  try {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return null;
  } on FirebaseAuthException catch (e) {
    return pesanFirebase(e);
  }
}

/// Mengembalikan null jika berhasil, atau pesan error.
Future<String?> daftar(String email, String password) async {
  sedangDaftar.value = true;
  try {
    await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    // Firebase otomatis login setelah daftar, jadi harus logout lagi.
    await FirebaseAuth.instance.signOut();
    return null;
  } on FirebaseAuthException catch (e) {
    return pesanFirebase(e);
  } finally {
    sedangDaftar.value = false;
  }
}

// ---------- Penentu halaman awal ----------

late final Stream<User?> _statusLogin =
    FirebaseAuth.instance.authStateChanges();

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.login, required this.home});

  final Widget login;
  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: sedangDaftar,
      builder: (context, mendaftar, _) => StreamBuilder<User?>(
        stream: _statusLogin,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          final user = FirebaseAuth.instance.currentUser;
          return (user == null || mendaftar) ? login : home;
        },
      ),
    );
  }
}
