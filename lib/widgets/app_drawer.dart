import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../core/theme/theme_provider.dart';
import '../services/auth_service.dart';
import '../services/avatar_store.dart';
import '../core/theme/app_theme.dart';
import '../models/user.dart';
import '../screens/profile/avatar_picker.dart';
import '../screens/profile/favorite_topics_screen.dart';
import '../screens/profile/download_offline_screen.dart';
import '../screens/profile/account_settings_screen.dart';
import '../features/shell/tab_switch_notifier.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  User? _currentUser;
  bool _isLoadingUser = true;
  String _avatarUrl = AvatarStore.fallbackAvatar;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.getUser();
    final avatar = await AvatarStore.load();
    if (mounted) {
      setState(() {
        _currentUser = user;
        _avatarUrl = avatar;
        _isLoadingUser = false;
      });
    }
  }

  /// Switches the shell's active tab without replacing the navigation stack.
  void _switchTab(BuildContext context, int index) {
    Navigator.pop(context);
    context.read<TabSwitchNotifier>().goTo(index);
  }

  void _pickAvatar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => AvatarPickerBottomSheet(
        currentAvatarUrl: _avatarUrl,
        onAvatarSelected: (url) async {
          await AvatarStore.save(url);
          if (mounted) setState(() => _avatarUrl = url);
        },
      ),
    );
  }


  Future<void> _showLogoutDialog(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Logout',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          content: Text(
            'Are you sure you want to log out?',
            style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (shouldLogout == true && context.mounted) {
      await AuthService.logout();
      if (!context.mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final ThemeData theme = Theme.of(context);
    final bool isLight = theme.brightness == Brightness.light;
    final Color drawerAccent =
        isLight ? AppColors.lightAccent2 : AppColors.electricCyan;

    return Drawer(
      backgroundColor: Colors.transparent,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          color: theme.cardColor.withValues(alpha: 0.97),
          child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: _pickAvatar,
                    child: Stack(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: theme.colorScheme.primary
                              .withValues(alpha: 0.2),
                          backgroundImage: NetworkImage(_avatarUrl),
                        ),
                        Positioned(
                          right: -2,
                          bottom: -2,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: drawerAccent,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.edit,
                              size: 11,
                              color: isLight ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                         Text(
                           _isLoadingUser
                               ? '...'
                               : (_currentUser?.name.isNotEmpty == true
                                   ? _currentUser!.name
                                   : 'Guest Hacker'),
                           style: const TextStyle(
                             color: Colors.white,
                             fontSize: 22,
                             fontWeight: FontWeight.w800,
                             height: 1.1,
                             letterSpacing: 0.2,
                           ),
                           maxLines: 1,
                           overflow: TextOverflow.ellipsis,
                         ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: drawerAccent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: drawerAccent.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.workspace_premium,
                                size: 12,
                                color: drawerAccent,
                              ),
                              const SizedBox(width: 4),
                               Text(
                                 'VIP Member',
                                 style: const TextStyle(
                                   fontSize: 10,
                                   fontWeight: FontWeight.bold,
                                   color: AppColors.electricCyan,
                                 ),
                               ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.local_fire_department,
                                color: theme.colorScheme.primary,
                                size: 12,
                              ),
                              const SizedBox(width: 2),
                               Text(
                                 '${_currentUser?.streakDays ?? 14}',
                                 style: const TextStyle(
                                   fontSize: 10,
                                   fontWeight: FontWeight.bold,
                                   color: AppColors.neonAmber,
                                 ),
                               ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: theme.dividerColor),

            // Links
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _buildDrawerItem(
                    context,
                    icon: Icons.calendar_today_outlined,
                    title: 'Daily Dose',
                    subtitle: "Today's curated deep-dive",
                    onTap: () => _switchTab(context, 2),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.map_outlined,
                    title: 'Explore',
                    subtitle: 'Paths, series & community buzz',
                    onTap: () => _switchTab(context, 1),
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.bookmark_border,
                    title: 'Saved Bookmarks',
                    subtitle: 'Your reading list',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoriteTopicsScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.download_for_offline_outlined,
                    title: 'Offline Downloads',
                    subtitle: 'Lessons available without internet',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const DownloadOfflineScreen()));
                    },
                  ),
                  _buildDrawerItem(
                    context,
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    subtitle: 'Account & preferences',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountSettingsScreen()));
                    },
                  ),
                ],
              ),
            ),

            Divider(color: theme.dividerColor),

            // Quick Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: Icon(
                  isLight ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: AppColors.electricCyan,
                ),
                iconColor: AppColors.electricCyan,
                textColor: Colors.white,
                title: Text(
                  'Theme: ${_themeLabel(themeProvider.themeMode)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: const Text(
                  'Tap to cycle Obsidian → Warm → Light',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                ),
                onTap: themeProvider.cycleTheme,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 24.0),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                ),
                iconColor: Colors.redAccent,
                textColor: Colors.redAccent,
                title: const Text(
                  'Log Out',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () => _showLogoutDialog(context),
              ),
            ),
          ],
        ),
      ),
      ),
      ),
    );
  }

  String _themeLabel(AppThemeMode mode) {
    switch (mode) {
      case AppThemeMode.obsidianDark:
        return 'Obsidian Dark';
      case AppThemeMode.warmCyberSlate:
        return 'Warm Cyber Slate';
      case AppThemeMode.frostLight:
        return 'Frost Light';
    }
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        leading: Icon(icon, color: AppColors.electricCyan),
        iconColor: AppColors.electricCyan,
        textColor: Colors.white,
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
        onTap: onTap,
        hoverColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
      ),
    );
  }
}
