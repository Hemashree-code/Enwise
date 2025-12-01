import 'package:enwise/screens/site_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/typography.dart';
import '../screens/dashboard_view.dart';
import '../screens/reports_view.dart';
import '../screens/device_details_view.dart';
import '../theme/app_colors.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../models/auth/user_data.dart';
import '../bloc/dashboard/dash_bloc.dart';
import '../bloc/dashboard/dash_event.dart';
import '../bloc/site_details_bloc_provider.dart';
import '../bloc/site_details/site_details_bloc.dart';
import '../bloc/site_details/site_details_event.dart';
import '../bloc/device_bloc_provider.dart';
import '../data-service/biometric_preference.dart';
import '../data-service/biometric/biometric_service.dart';
import '../bloc/auth/auth_event.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  bool _hasPrefetchedDashboard = false;
  bool _hasPrefetchedSiteDetails = false;
  bool _hasShownBiometricDialog = false;

  List<Widget> _buildScreens(BuildContext context, List<String> roles, {bool deviceBlocAvailable = false}) {
    // Build screens based on roles
    List<Widget> screens = [];
    List<NavItem> navItems = [];

    // Dashboard - check if role has access
    if (_hasAccessToRealTime(roles)) {
      screens.add(const SiteDetailsView());
      navItems.add(NavItem(icon: LucideIcons.layoutGrid, label: "Home"));
    }

    // Live - available to all roles (or adjust based on your requirements)
    screens.add(const DashboardView());
    navItems.add(NavItem(icon: LucideIcons.activity, label: "Live"));

    
    // Reports - check if role has access
    if (_hasAccessToReports(roles)) {
      screens.add(const ReportsView());
      navItems.add(NavItem(icon: LucideIcons.fileText, label: "Reports"));
    }

    // Device Details - check if role has access AND bloc is available
    if (_hasAccessToDevices(roles) && deviceBlocAvailable) {
      screens.add(const DeviceDetailsView());
      navItems.add(NavItem(icon: LucideIcons.cpu, label: "Devices"));
    }

    // Store nav items for navigation bar
    _navItems = navItems;
    
    return screens;
  }

  List<NavItem> _navItems = [];

  // Role-based access control methods
  // Adjust these based on your actual role names and requirements
  // Based on API: role is "site" from JWT and userRole is also "site" from site/summary
  bool _hasAccessToRealTime(List<String> roles) {
    // Allow access for site role and other admin roles
    return roles.any((role) => ['site', 'admin', 'operator', 'viewer', 'super_admin'].contains(role.toLowerCase()));
  }

  bool _hasAccessToReports(List<String> roles) {
    // Allow access for site role and admin/manager roles
    return roles.any((role) => ['site', 'admin', 'manager', 'super_admin'].contains(role.toLowerCase()));
  }

  bool _hasAccessToDevices(List<String> roles) {
    // Allow access for site role and admin/operator roles
    return roles.any((role) => ['site', 'admin', 'operator', 'super_admin'].contains(role.toLowerCase()));
  }

  @override
  void initState() {
    super.initState();
    print('DEBUG: MainScreen - initState called');
    // Pre-fetch dashboard data when MainScreen is created
    _prefetchDashboardData();
    
    // Also check state in initState as a fallback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final authState = context.read<AuthBloc>().state;
        print('DEBUG: MainScreen - initState postFrameCallback, checking state: ${authState.runtimeType}');
        if (authState is AuthBiometricVerified && 
            !_hasShownBiometricDialog && 
            authState.username != null && 
            authState.password != null) {
          print('DEBUG: MainScreen - Found AuthBiometricVerified in initState, showing dialog');
          _checkAndShowBiometricDialog(context, authState.username!, authState.password!);
        }
      }
    });
  }

  void _prefetchDashboardData() {
    if (!_hasPrefetchedDashboard) {
      _hasPrefetchedDashboard = true;
      // Pre-fetch dashboard data in background
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final dashBloc = context.read<DashBloc>();
        print('DEBUG: MainScreen - Pre-fetching dashboard data');
        dashBloc.add(const GetRealTimeDetailsRequested());
        dashBloc.add(const GetLatestStationParametersRequested());
        dashBloc.add(const GetStdDevTodayRequested());
      });
    }
  }

  void _prefetchSiteDetailsData(BuildContext context) {
    if (!_hasPrefetchedSiteDetails) {
      _hasPrefetchedSiteDetails = true;
      // Pre-fetch site details data in background
      WidgetsBinding.instance.addPostFrameCallback((_) {
        try {
          final siteDetailsBloc = context.read<SiteDetailsBloc>();
          print('DEBUG: MainScreen - Pre-fetching site details data');
          siteDetailsBloc.add(const GetSiteDetailsRequested());
        } catch (e) {
          print('DEBUG: MainScreen - SiteDetailsBloc not available: $e');
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        print('DEBUG: MainScreen - BlocListener state: ${state.runtimeType}');
        // Show biometric enable dialog after successful login if biometric is not enabled
        if (state is AuthBiometricVerified) {
          print('DEBUG: MainScreen - AuthBiometricVerified detected');
          print('DEBUG: MainScreen - username: ${state.username}, password: ${state.password != null ? "***" : null}');
          print('DEBUG: MainScreen - _hasShownBiometricDialog: $_hasShownBiometricDialog');
          
          if (!_hasShownBiometricDialog && 
              state.username != null && 
              state.password != null) {
            print('DEBUG: MainScreen - Calling _checkAndShowBiometricDialog');
            _checkAndShowBiometricDialog(context, state.username!, state.password!);
          } else {
            print('DEBUG: MainScreen - Skipping dialog: hasShown=$_hasShownBiometricDialog, username=${state.username != null}, password=${state.password != null}');
          }
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          // Accept both AuthAuthenticated and AuthBiometricVerified states
          UserData? userData;
          if (state is AuthAuthenticated) {
            userData = state.userData;
          } else if (state is AuthBiometricVerified) {
            userData = state.userData;
          } else {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

        final roles = userData.roles;
        
        // Wrap with bloc providers first, then build content
        Widget content;
        
        // Wrap with DeviceBlocProvider if user has access to devices (needs to be first)
        if (_hasAccessToDevices(roles)) {
          content = DeviceBlocProvider(
            child: Builder(
              builder: (deviceContext) {
                // Build main content inside DeviceBlocProvider - bloc is now available
                return _buildWrappedContent(deviceContext, roles, deviceBlocAvailable: true);
              },
            ),
          );
        } else {
          // Build content without DeviceBlocProvider
          content = _buildWrappedContent(context, roles, deviceBlocAvailable: false);
        }
        
        return content;
        },
      ),
    );
  }

  Future<void> _checkAndShowBiometricDialog(BuildContext context, String username, String password) async {
    print('DEBUG: MainScreen - _checkAndShowBiometricDialog called');
    // Check if biometric is enabled
    final isEnabled = BiometricPreference.isBiometricEnabled();
    print('DEBUG: MainScreen - Biometric enabled: $isEnabled');
    
    // Check if biometric is available on device
    final isAvailable = await BiometricService.isAvailable();
    print('DEBUG: MainScreen - Biometric available: $isAvailable');
    
    if (!isEnabled && isAvailable && !_hasShownBiometricDialog) {
      print('DEBUG: MainScreen - Conditions met, showing dialog');
      _hasShownBiometricDialog = true;
      
      String biometricTypeName = 'Biometric';
      final availableBiometrics = await BiometricService.getAvailableBiometrics();
      if (availableBiometrics.isNotEmpty) {
        biometricTypeName = BiometricService.getBiometricTypeName(availableBiometrics.first);
      }
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        print('DEBUG: MainScreen - Showing enable biometric dialog');
        _showEnableBiometricDialog(context, username, password, biometricTypeName);
      });
    } else {
      print('DEBUG: MainScreen - Dialog conditions not met: isEnabled=$isEnabled, isAvailable=$isAvailable, hasShown=$_hasShownBiometricDialog');
    }
  }

  Future<void> _showEnableBiometricDialog(
    BuildContext context,
    String username,
    String password,
    String biometricTypeName,
  ) async {
    print('DEBUG: MainScreen - _showEnableBiometricDialog called with biometricType: $biometricTypeName');
    if (!mounted) {
      print('DEBUG: MainScreen - Widget not mounted, cannot show dialog');
      return;
    }
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        print('DEBUG: MainScreen - Dialog builder called');
        return AlertDialog(
          backgroundColor: AppColors.zinc900,
          title: Text(
            'Enable Biometric Login?',
            style: AppTypography.title(
              size: 18,
              weight: AppTypography.fontWeightBold,
              color: Colors.white,
            ),
          ),
          content: Text(
            'Would you like to enable biometric login? You can use $biometricTypeName to login next time.',
            style: AppTypography.body(
              size: 14,
              color: AppColors.zinc400,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                print('DEBUG: MainScreen - User clicked "Not Now"');
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                'Not Now',
                style: AppTypography.body(
                  size: 14,
                  color: AppColors.zinc500,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                print('DEBUG: MainScreen - User clicked "Enable"');
                // Enable biometric
                final authBloc = dialogContext.read<AuthBloc>();
                authBloc.add(
                  AuthBiometricEnabled(
                    username: username,
                    password: password,
                  ),
                );
                Navigator.of(dialogContext).pop();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Biometric login enabled'),
                      backgroundColor: AppColors.emerald500,
                    ),
                  );
                }
              },
              child: Text(
                'Enable',
                style: AppTypography.body(
                  size: 14,
                  color: AppColors.emerald500,
                  weight: AppTypography.fontWeightBold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWrappedContent(BuildContext context, List<String> roles, {bool deviceBlocAvailable = false}) {
    // Build main content first
    final mainContent = _buildMainContent(context, roles, deviceBlocAvailable: deviceBlocAvailable);
    
    // Wrap with SiteDetailsBlocProvider if user has access
    if (_hasAccessToRealTime(roles)) {
      return SiteDetailsBlocProvider(
        child: Builder(
          builder: (innerContext) {
            // Prefetch site details after bloc provider is in tree
            _prefetchSiteDetailsData(innerContext);
            return mainContent; // Return the original content, not the wrapped one
          },
        ),
      );
    }
    
    return mainContent;
  }

  Widget _buildMainContent(BuildContext context, List<String> roles, {bool deviceBlocAvailable = false}) {
    // Build screens - but only if DeviceBloc is available when needed
    final screens = _buildScreens(context, roles, deviceBlocAvailable: deviceBlocAvailable);
    
    // Ensure selected index is valid
    if (_selectedIndex >= screens.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
          body: Stack(
            children: [
              screens.isNotEmpty ? screens[_selectedIndex] : const Center(
                child: Text(
                  'No access granted',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              // Bottom Navigation
              if (screens.isNotEmpty && _navItems.isNotEmpty)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 80.h,
                    decoration: BoxDecoration(
                      color: AppColors.zinc950,
                      border: Border(top: BorderSide(color: AppColors.zinc900)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _navItems.asMap().entries.map((entry) {
                        final index = entry.key;
                        final navItem = entry.value;
                        return _buildNavItem(index, navItem.icon, navItem.label);
                      }).toList(),
                    ),
                  ),
                ),
            ],
          ),
        );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.emerald500.withOpacity(0.1) : Colors.transparent,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              icon,
              color: isSelected ? AppColors.emerald500 : AppColors.zinc600,
              size: 24.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: AppTypography.overline(
              size: 10,
              weight: AppTypography.fontWeightBold,
              color: isSelected ? AppColors.emerald500 : AppColors.zinc600,
            ),
          ),
        ],
      ),
    );
  }
}

// Helper class for navigation items
class NavItem {
  final IconData icon;
  final String label;

  NavItem({required this.icon, required this.label});
}

