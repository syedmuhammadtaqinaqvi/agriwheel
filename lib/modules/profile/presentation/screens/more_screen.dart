import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/menu_section_header.dart';
import '../../../../core/widgets/responsive_body.dart';
import '../../../../core/widgets/sell_category_sheet.dart';
import '../../../auth/domain/auth_session.dart';
import '../widgets/logout_confirm_dialog.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthSession.instance,
      builder: (context, _) {
        final session = AuthSession.instance;
        final loggedIn = session.isLoggedIn;
        final name = loggedIn ? session.displayName : 'Guest';

        return ResponsiveBody(
          safeBottom: false,
          child: ListView(
            padding: const EdgeInsets.only(bottom: AppSpacing.shellBottomInset),
            children: [
              _ProfileHeader(
                name: name,
                subtitle: loggedIn ? 'Welcome back' : 'Sign in to manage listings',
                onViewProfile: loggedIn
                    ? () => context.push(RouteNames.editProfile)
                    : () => context.push(RouteNames.login),
                viewLabel: loggedIn ? 'View Profile' : 'Sign in',
              ),
              if (loggedIn)
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.margin, 0, AppSpacing.margin, AppSpacing.md),
                  child: Material(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      onTap: session.role == UserRole.seller
                          ? () => context.push(RouteNames.sellerCnic)
                          : null,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Icon(Icons.verified_user, color: AppColors.actionBlue.withValues(alpha: 0.8), size: 36),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Get verified (CNIC)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                  const SizedBox(height: 4),
                                  Text(
                                    session.role == UserRole.seller
                                        ? 'Optional — upload CNIC for a verified seller badge.'
                                        : 'For seller accounts only.',
                                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            if (session.role == UserRole.seller)
                              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const MenuSectionHeader(title: 'Personal'),
              MenuRow(icon: Icons.bookmark_border, title: 'Saved listings', onTap: () => context.push(RouteNames.savedListings)),
              MenuRow(icon: Icons.notifications_none, title: 'Notifications', onTap: () {}),
              MenuRow(icon: Icons.language, title: 'Choose language', onTap: () {}),
              const MenuSectionHeader(title: 'Products'),
              MenuRow(icon: Icons.local_shipping_outlined, title: 'Sell my truck / machinery', onTap: () => showSellCategorySheet(context)),
              MenuRow(
                icon: Icons.shopping_bag_outlined,
                title: 'Buy used',
                onTap: () => context.push(RouteNames.search, extra: const {'listingType': 'sale'}),
              ),
              MenuRow(
                icon: Icons.calendar_month_outlined,
                title: 'Rent a truck',
                badge: 'New',
                onTap: () => context.push(RouteNames.search, extra: const {'listingType': 'rent'}),
              ),
              MenuRow(icon: Icons.campaign_outlined, title: 'My ads', onTap: () => context.go(RouteNames.myAds)),
              const MenuSectionHeader(title: 'Explore'),
              MenuRow(icon: Icons.article_outlined, title: 'Blog', showChevron: true, onTap: () {}),
              MenuRow(icon: Icons.play_circle_outline, title: 'Videos', showChevron: true, onTap: () {}),
              if (loggedIn)
                MenuRow(icon: Icons.logout, title: 'Logout', onTap: () => showLogoutConfirmDialog(context)),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Need help? ',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    children: [
                      WidgetSpan(
                        child: GestureDetector(
                          onTap: () {},
                          child: const Text('Contact us', style: TextStyle(color: AppColors.actionBlue, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(child: Text('AgriWheel 1.0.0', style: TextStyle(color: AppColors.textSecondary, fontSize: 11))),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.name,
    required this.subtitle,
    required this.onViewProfile,
    required this.viewLabel,
  });

  final String name;
  final String subtitle;
  final VoidCallback onViewProfile;
  final String viewLabel;

  @override
  Widget build(BuildContext context) {
    final initials = name.split(' ').map((e) => e.isNotEmpty ? e[0] : '').take(2).join();
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.margin),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.actionBlue,
            child: Text(initials, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          FilledButton(
            onPressed: onViewProfile,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              minimumSize: const Size(0, 40),
            ),
            child: Text(viewLabel, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}