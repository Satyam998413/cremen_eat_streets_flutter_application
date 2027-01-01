import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_cubit.dart';
import '../../auth/presentation/auth_cubit.dart';
import '../../catalog/presentation/catalog_cubit.dart';
import 'edit_profile_screen.dart';
import 'profile_cubit.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = context.select((CatalogCubit c) => c.state.brand);
    final profile = context.select((ProfileCubit c) => c.state.profile);
    final isDark = context.select((ThemeCubit c) => c.state == ThemeMode.dark);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Account',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState is AuthAuthenticated ? authState.user : null;
          final displayName = profile.fullName.isNotEmpty
              ? profile.fullName
              : (user?.fullName ?? 'Guest Foodie');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primarySoft,
                        backgroundImage: (user?.avatarUrl != null &&
                                user!.avatarUrl!.isNotEmpty)
                            ? NetworkImage(user.avatarUrl!)
                            : null,
                        child: (user?.avatarUrl == null ||
                                user!.avatarUrl!.isEmpty)
                            ? Text(
                                displayName.isNotEmpty
                                    ? displayName[0].toUpperCase()
                                    : 'C',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              displayName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              (user?.email.isNotEmpty ?? false)
                                  ? user!.email
                                  : 'Sign in with Google to sync orders',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: isDark
                                    ? AppColors.darkMuted
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.edit_location_alt_rounded),
                      title: const Text(
                        'Edit Profile & Delivery Address',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        profile.hasAddress
                            ? '${profile.addressLine1}, ${profile.city} ${profile.pincode}'
                            : 'Set your name, address, pincode & GPS location',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                      ),
                      title: const Text(
                        'Dark Mode',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        isDark ? 'Warm espresso dark theme' : 'Clean cream light theme',
                        style: const TextStyle(fontSize: 12),
                      ),
                      value: isDark,
                      onChanged: (v) =>
                          context.read<ThemeCubit>().toggleTheme(v),
                    ),
                  ],
                ),
              ),
              if (brand.whatsappNumber != null &&
                  brand.whatsappNumber!.isNotEmpty) ...[
                const SizedBox(height: 14),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.chat_rounded,
                      color: AppColors.success,
                    ),
                    title: const Text('Chat on WhatsApp'),
                    onTap: () async {
                      final digits = brand.whatsappNumber!
                          .replaceAll(RegExp(r'[^0-9]'), '');
                      final uri = Uri.parse('https://wa.me/$digits');
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    },
                  ),
                ),
              ],
              const SizedBox(height: 20),
              if (user != null && !user.isGuest)
                OutlinedButton.icon(
                  onPressed: () => context.read<AuthCubit>().signOut(),
                  icon: const Icon(Icons.logout_rounded),
                  label: const Text('Sign Out'),
                )
              else
                ElevatedButton.icon(
                  onPressed: () => context.read<AuthCubit>().signInWithGoogle(),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Continue with Google'),
                ),
            ],
          );
        },
      ),
    );
  }
}
