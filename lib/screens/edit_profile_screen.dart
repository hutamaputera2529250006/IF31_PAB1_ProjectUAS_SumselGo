import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';
import 'package:logger/logger.dart';

import 'package:if31_pab1_projectuas_sumselgo/models/akun.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/akun_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/form_validators.dart';
import 'package:if31_pab1_projectuas_sumselgo/services/profile_image_service.dart';
import 'package:if31_pab1_projectuas_sumselgo/theme/app_colors.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/info_note.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/password_field.dart';
import 'package:if31_pab1_projectuas_sumselgo/widgets/profile_avatar.dart';

final Logger _logger = Logger();

const int _maxPhotoBytes = 1000000;

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    this.imagePicker = ProfileImageService.pickImage,
  });

  final PhotoPicker imagePicker;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  Akun? _account;

  Uint8List? _currentPhoto;

  Uint8List? _newPhoto;

  String? _emailError;

  bool _isLoading = true;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final Akun? account = await AkunService.getCurrentAccount();
      final Uint8List? photo = account == null
          ? null
          : await ProfileImageService.getImageBytes();
      if (!mounted) return;
      _nameController.text = account?.name ?? '';
      _emailController.text = account?.email ?? '';
      setState(() {
        _account = account;
        _currentPhoto = photo;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal memuat data edit profil',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _changePhoto() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Galeri'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Kamera'),
                onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
    if (source == null || !mounted) return;
    try {
      final Uint8List? bytes = await widget.imagePicker(source);
      if (!mounted || bytes == null) return;
      if (bytes.length > _maxPhotoBytes) {
        _showMessage('Foto terlalu besar. Pilih foto lain.');
        return;
      }
      setState(() {
        _newPhoto = bytes;
      });
    } catch (error, stackTrace) {
      _logger.e('Gagal memilih foto', error: error, stackTrace: stackTrace);
      if (!mounted) return;
      _showMessage('Gagal memilih foto.');
    }
  }

  String? _validateNewPassword(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return FormValidators.password(value);
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() {
      _emailError = null;
    });
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
    });
    try {
      final String newPassword = _passwordController.text.trim();
      final bool saved = await AkunService.updateProfile(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        newPassword: newPassword.isEmpty ? null : newPassword,
      );
      if (!mounted) return;
      if (!saved) {
        setState(() {
          _isSaving = false;
          _emailError = 'Email sudah dipakai akun lain.';
        });
        return;
      }
      final Uint8List? photo = _newPhoto;
      if (photo != null) {
        await ProfileImageService.saveImageBytes(photo);
        if (!mounted) return;
      }
      Navigator.pop(context, true);
    } catch (error, stackTrace) {
      _logger.e(
        'Gagal menyimpan profil',
        error: error,
        stackTrace: stackTrace,
      );
      if (!mounted) return;
      setState(() {
        _isSaving = false;
      });
      _showMessage('Gagal menyimpan profil. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_account == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Kamu perlu masuk untuk mengubah profil.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            decoration: const BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(32),
              ),
            ),
            child: Column(
              children: [
                ProfileAvatar(
                  photo: _newPhoto ?? _currentPhoto,
                  showCameraBadge: true,
                  onTap: _changePhoto,
                ),
                TextButton(
                  onPressed: _isSaving ? null : _changePhoto,
                  child: const Text(
                    'Ubah foto',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                    labelText: 'Password baru',
                    helperText: 'Kosongkan jika tidak ingin mengubah password',
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (String value) => _save(),
                    validator: _validateNewPassword,
                  ),
                  const SizedBox(height: 16),
                  const InfoNote(
                    text: 'Data akun disimpan terenkripsi di perangkat ini.',
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    child: const Text('Simpan'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _isSaving ? null : () => Navigator.pop(context),
                    child: const Text('Batal'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}