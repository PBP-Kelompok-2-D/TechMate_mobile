import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/models/profile.dart';
import 'package:techmate_mobile/routes/menu.dart';
import 'package:techmate_mobile/routes/report_form.dart';
import 'package:techmate_mobile/routes/profile_edit_form.dart';
import 'package:techmate_mobile/services/api_client.dart';
import 'package:techmate_mobile/services/auth_state.dart';
import 'package:techmate_mobile/widgets/bottom_nav.dart';

class ProfilePage extends StatefulWidget {
  final String? profileId;

  const ProfilePage({super.key, this.profileId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Profile> _profileFuture;

  String? get _targetProfileId =>
      widget.profileId ?? context.read<AuthState>().profileId;

  bool get _isOwnProfile {
    final myId = context.read<AuthState>().profileId;
    final targetId = _targetProfileId;
    return myId != null && targetId != null && myId == targetId;
  }

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
  }

  Future<Profile> _fetchProfile() {
    final targetId = _targetProfileId;
    if (targetId == null) {
      return Future.error('Silakan login terlebih dahulu.');
    }
    return context.read<ApiClient>().getProfileDetail(targetId);
  }

  @override
  Widget build(BuildContext context) {
    const darkCardColor = Color(0xFF0B1C2D);
    final authState = context.watch<AuthState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: darkCardColor,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FutureBuilder<Profile>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat profil:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _profileFuture = _fetchProfile();
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = snapshot.data!;
          final displayBio =
              profile.bio.isNotEmpty ? profile.bio : 'Belum ada bio.';
          final hasAvatar =
              profile.avatar != null && profile.avatar!.isNotEmpty;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _profileFuture = _fetchProfile();
              });
              await _profileFuture;
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: const EdgeInsets.symmetric(
                        vertical: 24,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: darkCardColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey,
                            backgroundImage: hasAvatar
                                ? NetworkImage(profile.avatar!)
                                : null,
                            child: !hasAvatar
                                ? const Icon(
                                    Icons.person_rounded,
                                    size: 56,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            profile.username,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Bio
                    Container(
                      width: MediaQuery.of(context).size.width,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: darkCardColor,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '"$displayBio"',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color.fromARGB(179, 253, 246, 246),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Market & Contact
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            decoration: BoxDecoration(
                              color: darkCardColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.storefront_rounded,
                                  size: 38,
                                  color: Colors.white,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Market Items',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            decoration: BoxDecoration(
                              color: darkCardColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Column(
                              children: [
                                Icon(
                                  Icons.phone_in_talk_rounded,
                                  size: 38,
                                  color: Colors.white,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Contact',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    if (_isOwnProfile) ...[
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: ElevatedButton(
                          onPressed: () async {
                            final updated = await Navigator.push<bool>(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ProfileEditFormPage(profile: profile),
                              ),
                            );
                            if (updated == true && mounted) {
                              setState(() {
                                _profileFuture = _fetchProfile();
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                Theme.of(context).scaffoldBackgroundColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Edit'),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Logout
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: ElevatedButton(
                          onPressed: () async {
                            await context.read<AuthState>().logout();
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                const SnackBar(
                                  content: Text('Berhasil logout.'),
                                ),
                              );
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MyHomePage(),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF820000),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Logout'),
                        ),
                      ),
                    ] else if (authState.isLoggedIn) ...[
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final targetId = profile.id ?? _targetProfileId;
                            if (targetId == null) return;

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReportFormPage(
                                  profileId: targetId,
                                  reportedUsername: profile.username,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.flag_rounded),
                          label: const Text('Report User'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF820000),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomNavigationBar:
          widget.profileId == null ? const BottomNav(currentIndex: 4) : null,
    );
  }
}
