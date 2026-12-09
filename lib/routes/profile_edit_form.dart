import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/profile.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';
import 'package:techmate_mobile/widgets/auth_guard.dart';

class ProfileEditFormPage extends StatefulWidget {
  final Profile profile;

  const ProfileEditFormPage({super.key, required this.profile});

  @override
  State<ProfileEditFormPage> createState() => _ProfileEditFormPageState();
}

class _ProfileEditFormPageState extends State<ProfileEditFormPage> {
  final _formKey = GlobalKey<FormState>();
  late String _avatar;
  late String _bio;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _avatar = widget.profile.avatar ?? '';
    _bio = widget.profile.bio;
  }

  bool _isValidHttpUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;

    final authState = context.read<AuthState>();
    final token = authState.token;
    final profileId = widget.profile.id ?? authState.profileId;
    if (token == null || profileId == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await context.read<ApiClient>().updateProfile(
        profileId,
        bio: _bio.trim(),
        avatar: _avatar.trim(),
        token: token,
      );
      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Profil Diperbarui'),
            content: const Text('Perubahan profil berhasil disimpan.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext); // tutup dialog
                  Navigator.pop(
                    context,
                    true,
                  ); // kembali ke ProfilePage dengan sinyal sukses
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await context.read<AuthState>().logout();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Sesi tidak valid atau habis. Silakan login ulang.',
              ),
            ),
          );
      } else if (e.statusCode == 403) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Anda tidak memiliki izin untuk mengedit profil ini.',
              ),
            ),
          );
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Gagal memperbarui profil (${e.statusCode}).'),
            ),
          );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const darkCardColor = Color(0xFF0B1C2D);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: darkCardColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info Akun (Read-Only)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: darkCardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.grey,
                      backgroundImage: _isValidHttpUrl(_avatar.trim())
                          ? NetworkImage(_avatar.trim())
                          : null,
                      child: !_isValidHttpUrl(_avatar.trim())
                          ? const Icon(
                              Icons.person_rounded,
                              size: 30,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Username',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            widget.profile.username,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Input URL
              TextFormField(
                initialValue: _avatar,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: 'URL Foto Profil / Avatar (Opsional)',
                  hintText: 'https://example.com/avatar.jpg',
                  floatingLabelStyle: const TextStyle(
                    color: Colors.lightBlueAccent,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(
                      color: Colors.white,
                      width: 1.0,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(
                      color: Colors.lightBlueAccent,
                      width: 2.0,
                    ),
                  ),
                ),
                onChanged: (String? value) {
                  setState(() {
                    _avatar = value ?? '';
                  });
                },
                validator: (String? value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isNotEmpty && !_isValidHttpUrl(trimmed)) {
                    return 'Masukkan URL valid yang diawali http:// atau https://';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Bio
              TextFormField(
                initialValue: _bio,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Ceritakan singkat tentang dirimu...',
                  alignLabelWithHint: true,
                  floatingLabelStyle: const TextStyle(
                    color: Colors.lightBlueAccent,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(
                      color: Colors.white,
                      width: 1.0,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(5),
                    borderSide: const BorderSide(
                      color: Colors.lightBlueAccent,
                      width: 2.0,
                    ),
                  ),
                ),
                onChanged: (String? value) {
                  setState(() {
                    _bio = value ?? '';
                  });
                },
              ),
              const SizedBox(height: 20),

              // Tombol Simpan
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkCardColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Simpan Perubahan',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
