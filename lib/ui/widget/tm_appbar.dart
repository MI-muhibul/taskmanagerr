// You must add this import for base64Decode
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:taskmanager/ui/controller/auth_controller.dart';
import 'package:taskmanager/ui/screens/loginpage.dart';
import 'package:taskmanager/ui/screens/update_profile.dart';

class TMAppBar extends StatefulWidget implements PreferredSizeWidget {
  const TMAppBar({super.key, this.fromUpdateProfile});

  final bool? fromUpdateProfile;

  @override
  State<TMAppBar> createState() => _TMAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _TMAppBarState extends State<TMAppBar> {
  // Change: Extracted profile image logic into a helper method
  Widget _buildProfileImage() {
    final photoString = AuthController.userModel?.photo;

    if (photoString == null || photoString.isEmpty) {
      return const Icon(Icons.person);
    }

    try {
      // Handle the 'data:image/...' prefix if it exists
      String base64String = photoString;
      if (photoString.startsWith('data:image')) {
        base64String = photoString.split(',').last;
      }

      // Change: Use base64Decode, NOT jsonDecode
      final imageBytes = base64Decode(base64String);
      return Image.memory(
        imageBytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } catch (e) {
      // Handle cases where the Base64 string is corrupt
      return const Icon(Icons.error_outline);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.green,
      title: GestureDetector(
        onTap: () {
          if (widget.fromUpdateProfile ?? false) {
            return;
          }
          Navigator.pushNamed(context, UpdateProfileScreen.name);
        },
        child: Row(
          // Change: Removed 'spacing' property
          children: [
            // Change: Added radius, background, and clipping
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white,
              // Ensures image is clipped
              child: _buildProfileImage(),
            ),
            // Change: Added SizedBox for spacing
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    // Change: Used null-safe access
                    AuthController.userModel?.fullName ?? 'User Name',
                    style: Theme.of(
                      context,
                    ).textTheme.titleSmall?.copyWith(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    // Change: Used null-safe access
                    AuthController.userModel?.email ?? 'user@email.com',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        IconButton(onPressed: _signOut, icon: const Icon(Icons.logout)),
      ],
    );
  }

  Future<void> _signOut() async {
    await AuthController.clearUserData();

    // Change: CRITICAL mounted check after await
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.name,
      (predicate) => false,
    );
  }
}
