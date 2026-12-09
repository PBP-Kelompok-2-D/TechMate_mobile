import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:techmate_mobile/routes/profile_page.dart';
import 'package:techmate_mobile/services/api_client.dart';

Future<void> openUserProfileByUsername(
  BuildContext context,
  String username,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final profileId =
        await context.read<ApiClient>().getProfileIdByUsername(username);
    if (!context.mounted) return;

    if (profileId == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Profil untuk "$username" tidak ditemukan.')),
        );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfilePage(profileId: profileId),
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Gagal membuka profil: $e')),
      );
  }
}