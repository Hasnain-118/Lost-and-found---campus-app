import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

/// Circular profile picture that stays in sync with Firestore (`users/{uid}`).
///
/// When [imageUrl] is provided it is used directly. Otherwise the widget listens
/// to `users/{uid}.profileImageUrl` and updates automatically across screens.
class UserProfileAvatar extends StatelessWidget {
  const UserProfileAvatar({
    super.key,
    this.size = 56,
    this.borderColor = Colors.white,
    this.imageUrl,
    this.showEditBadge = false,
    this.onTap,
  });

  /// Diameter of the circle.
  final double size;

  /// Color of the ring around the photo.
  final Color borderColor;

  /// Optional explicit image URL (overrides Firestore stream).
  final String? imageUrl;

  /// Shows a small camera badge (used on profile screen).
  final bool showEditBadge;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final explicit = imageUrl?.trim();
    if (explicit != null && explicit.isNotEmpty) {
      return _buildAvatar(context, explicit);
    }

    if (Firebase.apps.isEmpty) {
      return _buildAvatar(context, null);
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return _buildAvatar(context, null);
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final url = (data?['profileImageUrl'] ?? '').toString().trim();
        return _buildAvatar(context, url.isEmpty ? null : url);
      },
    );
  }

  Widget _buildAvatar(BuildContext context, String? url) {
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFEFEDFF),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: url != null && url.isNotEmpty
            ? Image.network(
                url,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => _fallback(),
              )
            : _fallback(),
      ),
    );

    final withBadge = showEditBadge
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: size * 0.34,
                  height: size * 0.34,
                  decoration: BoxDecoration(
                    color: const Color(0xFF5140EB),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: Icon(
                    Icons.camera_alt,
                    size: size * 0.17,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (onTap == null) return withBadge;
    return GestureDetector(onTap: onTap, child: withBadge);
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      color: const Color(0xFFEFEDFF),
      alignment: Alignment.center,
      child: Icon(
        Icons.person,
        size: size * 0.52,
        color: const Color(0xFF5140EB),
      ),
    );
  }
}
