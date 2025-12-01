import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../screens/alerts.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../utils/navigation_helper.dart';

class AppHeader extends StatelessWidget {
  final String title;
  const AppHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: EdgeInsets.fromLTRB(24.w, 60.h, 24.w, 20.h),
          decoration: BoxDecoration(
            color: AppColors.zinc950.withOpacity(0.8),
            border: Border(bottom: BorderSide(color: AppColors.zinc900.withOpacity(0.5))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "ENWISE",
                    style: AppTypography.overline(
                      size: 12,
                      weight: AppTypography.fontWeightBold,
                      color: AppColors.emerald500,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    title,
                    style: AppTypography.display4(
                      size: 20,
                      weight: AppTypography.fontWeightBold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Stack(
                    children: [
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          createSwipeableRoute(const AlertsScreen()),
                        ),
                        child: Icon(LucideIcons.bell, color: AppColors.zinc400, size: 24.sp),
                      ),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          width: 8.w,
                          height: 8.h,
                          decoration: BoxDecoration(
                            color: AppColors.emerald500,
                            shape: BoxShape.circle,
                          ),
                        ),
                      )
                    ],
                  ),
                  SizedBox(width: 16.w),
                  InkWell(
                    onTap: () => _showUserMenu(context),
                    borderRadius: BorderRadius.circular(16.r),
                    child: Container(
                      width: 32.w,
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: AppColors.emerald900.withOpacity(0.5),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.emerald500.withOpacity(0.3)),
                      ),
                      child: Center(
                        child: Icon(LucideIcons.user, color: AppColors.emerald500, size: 16.sp),
                      ),
                    ),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  void _showUserMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext bottomSheetContext) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.zinc900,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          ),
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: AppColors.zinc700,
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              // Visit Site option
              ListTile(
                leading: Icon(
                  LucideIcons.globe,
                  color: AppColors.emerald500,
                  size: 24.sp,
                ),
                title: Text(
                  'Visit Site',
                  style: AppTypography.body(
                    color: AppColors.zinc100,
                    weight: AppTypography.fontWeightMedium,
                  ),
                ),
                subtitle: Text(
                  'https://salieabs.com/',
                  style: AppTypography.caption(
                    color: AppColors.zinc500,
                  ),
                ),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _visitSite(context);
                },
              ),
              Divider(color: AppColors.zinc800, height: 1.h),
              // Logout option
              ListTile(
                leading: Icon(
                  LucideIcons.logOut,
                  color: AppColors.rose500,
                  size: 24.sp,
                ),
                title: Text(
                  'Logout',
                  style: AppTypography.body(
                    color: AppColors.rose500,
                    weight: AppTypography.fontWeightMedium,
                  ),
                ),
                subtitle: Text(
                  'Sign out from your account',
                  style: AppTypography.caption(
                    color: AppColors.zinc500,
                  ),
                ),
                onTap: () {
                  Navigator.pop(bottomSheetContext);
                  _handleLogout(context);
                },
              ),
              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }

  Future<void> _visitSite(BuildContext context) async {
    final url = Uri.parse('https://salieabs.com/');
    try {
      // Try to launch URL directly without canLaunchUrl check
      // This avoids the channel connection issue
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
      
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open website. Please check your internet connection.'),
            backgroundColor: AppColors.rose500,
          ),
        );
      }
    } catch (e) {
      print('DEBUG: Error opening website: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening website: ${e.toString().replaceAll('PlatformException:', '').trim()}'),
            backgroundColor: AppColors.rose500,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _handleLogout(BuildContext context) {
    // Show confirmation dialog
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.zinc900,
        title: Text(
          'Logout',
          style: AppTypography.title(color: AppColors.zinc100),
        ),
        content: Text(
          'Are you sure you want to logout?',
          style: AppTypography.body(color: AppColors.zinc400),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: AppTypography.body(color: AppColors.zinc400),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // Dispatch logout event to AuthBloc
              context.read<AuthBloc>().add(const AuthLogoutRequested());
              // Show success message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully'),
                  backgroundColor: AppColors.emerald500,
                ),
              );
            },
            child: Text(
              'Logout',
              style: AppTypography.body(color: AppColors.rose500),
            ),
          ),
        ],
      ),
    );
  }
}


