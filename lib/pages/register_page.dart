import 'package:flutter/material.dart';

import '../services/auth_helper.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _konfirmasi = TextEditingController();
  bool _proses = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (_proses || !_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _proses = true);
    final error = await daftar(_email.text, _password.text);
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Registrasi berhasil, silakan login')),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context); // kembali ke halaman login
    } else {
      setState(() => _proses = false);
    }
  }

  Widget _kolom(
    String label,
    TextEditingController controller,
    String? Function(String?) validator, {
    bool rahasia = false,
    TextInputType? keyboard,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        obscureText: rahasia,
        keyboardType: keyboard,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kolom('Email', _email, validasiEmail,
                  keyboard: TextInputType.emailAddress),
              _kolom('Password', _password, validasiPasswordDaftar,
                  rahasia: true),
              _kolom('Konfirmasi password', _konfirmasi,
                  (v) => validasiKonfirmasi(v, _password.text),
                  rahasia: true),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _proses ? null : _daftar,
                child: Text(_proses ? 'Memproses...' : 'Daftar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
