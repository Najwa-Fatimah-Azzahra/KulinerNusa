import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const AppHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 20),
  });

  factory AppHeader.title({
    Key? key,
    required String title,
    String? subtitle,
    List<Widget> actions = const [],
  }) {
    return AppHeader(
      key: key,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.cream, fontSize: 13, fontWeight: FontWeight.w400),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          ...actions,
        ],
      ),
    );
  }

  factory AppHeader.back({
    Key? key,
    required String title,
    String? subtitle,
    VoidCallback? onBack,
    VoidCallback? onRefresh,
    bool centerTitle = false,
  }) {
    return AppHeader(
      key: key,
      child: Row(
        children: [
          _HeaderCircleButton(
            icon: Icons.arrow_back,
            onPressed: onBack,
            tooltip: 'Kembali',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null && subtitle.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(color: AppColors.cream, fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          if (onRefresh != null)
            IconButton(
              icon: const Icon(Icons.refresh, color: AppColors.cream),
              tooltip: 'Segarkan',
              onPressed: onRefresh,
            )
          else if (centerTitle)
            const SizedBox(width: 44),
        ],
      ),
    );
  }

  factory AppHeader.home({
    Key? key,
    required String locationText,
    String? greeting,
    bool showLogo = true,
    TextEditingController? searchController,
    VoidCallback? onLocationTap,
    VoidCallback? onSearchTap,
    ValueChanged<String>? onSearchSubmitted,
    Widget? trailing,
  }) {
    return AppHeader(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (showLogo) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Image.asset('assets/images/logo.jpg', height: 28, fit: BoxFit.contain),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onLocationTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_on_outlined, color: AppColors.cream, size: 15),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            locationText,
                            style: const TextStyle(color: AppColors.cream, fontSize: 12, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onLocationTap != null) ...[
                          const SizedBox(width: 2),
                          const Icon(Icons.keyboard_arrow_down, color: AppColors.cream, size: 16),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
          if (!showLogo && greeting != null && greeting.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              greeting,
              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onSearchTap,
            child: AbsorbPointer(
              absorbing: onSearchTap != null,
              child: TextField(
                controller: searchController,
                onSubmitted: onSearchSubmitted,
                style: const TextStyle(color: AppColors.ink, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Cari rawon, soto, warung...',
                  hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
                  prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 20),
                  filled: true,
                  fillColor: AppColors.surface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  factory AppHeader.profile({
    Key? key,
    required String initials,
    required String name,
    required String email,
    required String roleLabel,
    ImageProvider? avatarImage,
    VoidCallback? onAvatarTap,
    VoidCallback? onNameTap,
  }) {
    return AppHeader(
      key: key,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Row(
        children: [
          GestureDetector(
            onTap: onAvatarTap,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.yellow,
                  backgroundImage: avatarImage,
                  child: avatarImage == null
                      ? Text(
                          initials,
                          style: const TextStyle(color: AppColors.brownDark, fontSize: 20, fontWeight: FontWeight.w800),
                        )
                      : null,
                ),
                if (onAvatarTap != null)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.brown,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.surface, width: 1.5),
                      ),
                      child: const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 13),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: onNameTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (onNameTap != null) ...[
                        const SizedBox(width: 6),
                        const Icon(Icons.edit_outlined, color: AppColors.cream, size: 16),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(color: AppColors.cream, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.yellow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    roleLabel,
                    style: const TextStyle(color: AppColors.brownDark, fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.brownDark, AppColors.brownHeader],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;

  const _HeaderCircleButton({required this.icon, this.onPressed, required this.tooltip});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () => Navigator.of(context).maybePop(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, color: AppColors.ink, size: 20),
          ),
        ),
      ),
    );
  }
}
