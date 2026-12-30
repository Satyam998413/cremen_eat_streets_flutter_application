import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/pricing_gst_cart.dart';
import '../../auth/presentation/auth_cubit.dart';
import '../../cart/presentation/cart_cubit.dart';
import '../../catalog/presentation/catalog_cubit.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final brand = context.select((CatalogCubit c) => c.state.brand);
    final cartTier = context.select((CartCubit c) => c.state.tier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Account & Store',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState is AuthAuthenticated ? authState.user : null;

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
                        child: Text(
                          (user?.fullName.isNotEmpty ?? false)
                              ? user!.fullName[0].toUpperCase()
                              : 'C',
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user?.fullName ?? 'Guest Foodie',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w800, fontSize: 16),
                            ),
                            Text(
                              (user?.email.isNotEmpty ?? false)
                                  ? user!.email
                                  : 'Sign in with Google to sync orders',
                              style: const TextStyle(
                                  fontSize: 12.5, color: AppColors.textMuted),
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
                child: SwitchListTile(
                  title: const Text(
                    'Wholesale Pricing Preview',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: const Text(
                    'B2B rates (verified server-side for approved wholesalers)',
                    style: TextStyle(fontSize: 12),
                  ),
                  value: cartTier == PricingTier.wholesale,
                  onChanged: (v) => context.read<CartCubit>().setPricingTier(
                        v ? PricingTier.wholesale : PricingTier.retail,
                      ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.store_rounded),
                      title: Text(brand.company),
                      subtitle: Text(brand.address),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.verified_user_rounded),
                      title: Text('FSSAI: ${brand.fssaiNumber}'),
                      subtitle: Text('GSTIN: ${brand.gstNumber}'),
                    ),
                    if (brand.whatsappNumber != null &&
                        brand.whatsappNumber!.isNotEmpty) ...[
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.chat_rounded,
                            color: AppColors.success),
                        title: const Text('Chat on WhatsApp'),
                        onTap: () async {
                          final digits = brand.whatsappNumber!
                              .replaceAll(RegExp(r'[^0-9]'), '');
                          final uri = Uri.parse('https://wa.me/$digits');
                          await launchUrl(uri,
                              mode: LaunchMode.externalApplication);
                        },
                      ),
                    ],
                  ],
                ),
              ),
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
