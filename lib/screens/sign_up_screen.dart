import 'package:flutter/material.dart';

import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/form_validators.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/auth_header.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/info_note.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/password_field.dart';

final Logger _logger = Logger();

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // TODO: 1. Kunci formulir, pengendali isian, pesan error, dan status proses.
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  String? _emailError;

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    setState(() {
      _emailError = null;
    });
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
    });
    try {
      final Akun? akun = await AkunService.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (!mounted) return;
      if (akun == null) {
        setState(() {
          _isLoading = false;
          _emailError = 'Email sudah terdaftar.';
        });
        return;
      }
      _goToProfile();
    } catch (error, stackTrace) {
      _logger.e('Gagal mendaftar', error: error, stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _emailError = 'Terjadi kesalahan. Coba lagi.';
      });
    }
  }

  void _goToProfile() {
    final NavigatorState navigator = Navigator.of(context);
    navigator.popUntil((Route<dynamic> route) => route.isFirst);
    navigator.pushReplacementNamed('/', arguments: 3);
  }

  void _openSignIn() {
    Navigator.pushReplacementNamed(context, '/signin');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // TODO: 2. Kepala berisi logo, judul, dan keterangan.
            const AuthHeader(
              title: 'Daftar ke SumselGo',
              subtitle:
                  'Buat akun untuk menyimpan destinasi favoritmu '
                  'di Sumatera Selatan.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // TODO: 3. Isian nama, email, dan password.
                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      validator: (String? value) =>
                          FormValidators.notEmpty(value, 'Nama'),
                      decoration: const InputDecoration(
                        labelText: 'Nama',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      validator: FormValidators.email,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        errorText: _emailError,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 20),
                    PasswordField(
                      controller: _passwordController,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (String value) => _signUp(),
                      validator: FormValidators.password,
                    ),
                    const SizedBox(height: 24),
                    // TODO: 4. Tombol Daftar.
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _signUp,
                      icon: const Icon(Icons.person_add_alt_1),
                      label: const Text('Daftar'),
                    ),
                    const SizedBox(height: 16),
                    // TODO: 5. Tautan ke layar Masuk dan catatan.
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text('Sudah punya akun?'),
                        TextButton(
                          onPressed: _openSignIn,
                          child: const Text('Masuk'),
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