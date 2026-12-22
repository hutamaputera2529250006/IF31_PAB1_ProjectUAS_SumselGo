import 'package:flutter/material.dart';

import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/form_validators.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/auth_header.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/info_note.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/password_field.dart';

final Logger _logger = Logger();

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // TODO: 1. Kunci formulir, pengendali isian, pesan error, dan status proses.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  String? _errorText;

  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() {
      _errorText = null;
    });
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final bool success = await AkunService.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (!mounted) return;
      if (!success) {
        setState(() {
          _isLoading = false;
          _errorText = 'Email atau password salah.';
        });
        return;
      }
      _goToProfile();
    } catch (error, stackTrace) {
      _logger.e('Gagal masuk', error: error, stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorText = 'Terjadi kesalahan. Coba lagi.';
      });
    }
  }

  void _goToProfile() {
    final NavigatorState navigator = Navigator.of(context);
    navigator.popUntil((Route<dynamic> route) => route.isFirst);
    navigator.pushReplacementNamed('/', arguments: 3);
  }

  void _openSignUp() {
    Navigator.pushReplacementNamed(context, '/signup');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Masuk')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // TODO: 2. Kepala berisi logo, judul, dan keterangan.
            const AuthHeader(
              title: 'Masuk ke SumselGo',
              subtitle:
                  'Masuk dengan email dan password untuk menyimpan '
                  'destinasi favoritmu.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // TODO: 3. Isian email dan password.
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: (String? value) =>
                          FormValidators.notEmpty(value, 'Email'),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PasswordField(
                      controller: _passwordController,
                      errorText: _errorText,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (String value) => _signIn(),
                      validator: (String? value) =>
                          FormValidators.notEmpty(value, 'Password'),
                    ),
                    const SizedBox(height: 24),
                    // TODO: 4. Tombol Masuk.
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _signIn,
                      icon: const Icon(Icons.login),
                      label: const Text('Masuk'),
                    ),
                    const SizedBox(height: 16),
                    // TODO: 5. Tautan ke layar Daftar dan catatan.
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Belum punya akun?'),
                        TextButton(
                          onPressed: _openSignUp,
                          child: const Text('Daftar'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const InfoNote(
                      text: 'Data akun disimpan terenkripsi di perangkat ini.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}