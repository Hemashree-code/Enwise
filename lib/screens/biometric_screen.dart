import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';
import '../data-service/biometric/biometric_service.dart';
import '../data-service/auth/auth_service.dart';

class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});

  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> {
  bool _isAuthenticating = false;
  bool _biometricAvailable = false;
  String _biometricTypeName = 'Biometric';
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    print('DEBUG: BiometricScreen - initState called');
    // Check biometric availability asynchronously (don't block UI)
    _checkBiometricAvailability();
    // Automatically trigger biometric authentication after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        print('DEBUG: BiometricScreen - Auto-triggering authentication');
        _authenticate();
      }
    });
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      final isAvailable = await BiometricService.isAvailable();
      if (isAvailable) {
        final availableBiometrics = await BiometricService.getAvailableBiometrics();
        if (availableBiometrics.isNotEmpty) {
          setState(() {
            _biometricAvailable = true;
            _biometricTypeName = BiometricService.getBiometricTypeName(
              availableBiometrics.first,
            );
          });
        }
      } else {
        setState(() {
          _biometricAvailable = false;
        });
      }
    } catch (e) {
      print('DEBUG: BiometricScreen - Error checking availability: $e');
      setState(() {
        _biometricAvailable = false;
      });
    }
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) {
      print('DEBUG: BiometricScreen - Already authenticating, skipping');
      return;
    }

    print('DEBUG: BiometricScreen - Starting authentication');
    setState(() {
      _isAuthenticating = true;
      _errorMessage = null;
    });

    try {
      print('DEBUG: BiometricScreen - Calling BiometricService.authenticate');
      final success = await BiometricService.authenticate(
        localizedReason: 'Please authenticate to access Enwise',
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('DEBUG: BiometricScreen - Authentication timed out');
          return false;
        },
      );

      print('DEBUG: BiometricScreen - Authentication result: $success');

      if (mounted) {
        if (success) {
          print('DEBUG: BiometricScreen - Authentication successful, proceeding to dashboard');
          // Get user data from current state
          final authState = context.read<AuthBloc>().state;
          if (authState is AuthNeedsBiometric) {
            print('DEBUG: BiometricScreen - Dispatching AuthBiometricVerificationSuccess');
            context.read<AuthBloc>().add(
              AuthBiometricVerificationSuccess(authState.userData),
            );
          } else {
            print('DEBUG: BiometricScreen - WARNING: State is not AuthNeedsBiometric, it is: ${authState.runtimeType}');
          }
        } else {
          print('DEBUG: BiometricScreen - Authentication failed or cancelled, redirecting to login');
          // If biometric fails or is cancelled, redirect to login screen
          // Clear stored token to force login
          await AuthService.logout();
          if (mounted) {
            context.read<AuthBloc>().add(const AuthRequestLogout());
          }
        }
      }
    } catch (e) {
      print('DEBUG: BiometricScreen - Exception during authentication: $e');
      if (mounted) {
        // On exception, also redirect to login
        await AuthService.logout();
        context.read<AuthBloc>().add(const AuthRequestLogout());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: BiometricScreen - build called, _biometricAvailable: $_biometricAvailable, _isAuthenticating: $_isAuthenticating');
    return Scaffold(
      backgroundColor: AppColors.zinc950,
      body: Stack(
        children: [
          // Background effects
          Positioned(
            top: -100.h,
            right: -100.w,
            child: Container(
              width: 300.w,
              height: 300.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.emerald500.withOpacity(0.1),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          Positioned(
            bottom: -50.h,
            left: -50.w,
            child: Container(
              width: 200.w,
              height: 200.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.emerald900.withOpacity(0.2),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),

          // Main content
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Biometric icon
                  Container(
                    width: 120.w,
                    height: 120.h,
                    decoration: BoxDecoration(
                      color: AppColors.zinc900,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _isAuthenticating
                            ? AppColors.emerald500
                            : AppColors.zinc800,
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.emerald500.withOpacity(0.2),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: _isAuthenticating
                        ? Center(
                            child: SizedBox(
                              width: 40.w,
                              height: 40.h,
                              child: CircularProgressIndicator(
                                color: AppColors.emerald500,
                                strokeWidth: 3,
                              ),
                            ),
                          )
                        : Icon(
                            _getBiometricIcon(),
                            size: 60.sp,
                            color: AppColors.emerald500,
                          ),
                  ),

                  SizedBox(height: 32.h),

                  // Title
                  Text(
                    'Biometric Authentication',
                    style: AppTypography.headline(
                      size: 28,
                      weight: AppTypography.fontWeightBold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 16.h),

                  // Subtitle
                  Text(
                    _isAuthenticating
                        ? 'Please authenticate using $_biometricTypeName'
                        : 'Tap the button below to authenticate',
                    style: AppTypography.body(
                      size: 14,
                      weight: AppTypography.fontWeightRegular,
                      color: AppColors.zinc400,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  if (_errorMessage != null) ...[
                    SizedBox(height: 24.h),
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: AppColors.rose500.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: AppColors.rose500.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            LucideIcons.alertCircle,
                            color: AppColors.rose500,
                            size: 20.sp,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: AppTypography.body(
                                size: 12,
                                weight: AppTypography.fontWeightRegular,
                                color: AppColors.rose500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  SizedBox(height: 48.h),

                  // Authenticate button
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isAuthenticating ? null : _authenticate,
                      borderRadius: BorderRadius.circular(16.r),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 56.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: _isAuthenticating
                              ? AppColors.zinc800
                              : AppColors.emerald500,
                          borderRadius: BorderRadius.circular(16.r),
                          boxShadow: _isAuthenticating
                              ? []
                              : [
                                  BoxShadow(
                                    color: AppColors.emerald500.withOpacity(0.25),
                                    blurRadius: 20,
                                    offset: Offset(0, 10.h),
                                  ),
                                ],
                        ),
                        child: Center(
                          child: _isAuthenticating
                              ? SizedBox(
                                  width: 24.w,
                                  height: 24.h,
                                  child: CircularProgressIndicator(
                                    color: AppColors.zinc950,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _getBiometricIcon(),
                                      color: AppColors.zinc950,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 12.w),
                                    Text(
                                      'Authenticate',
                                      style: AppTypography.title(
                                        size: 16,
                                        weight: AppTypography.fontWeightBold,
                                        color: AppColors.zinc950,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Option to use username/password login if biometric fails or is not available
                  TextButton(
                    onPressed: () async {
                      // If user wants to use username/password, redirect to login
                      // Clear stored token to force login
                      await AuthService.logout();
                      if (mounted) {
                        context.read<AuthBloc>().add(const AuthRequestLogout());
                      }
                    },
                    child: Text(
                      'Use Username & Password',
                      style: AppTypography.body(
                        size: 12,
                        weight: AppTypography.fontWeightRegular,
                        color: AppColors.zinc500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getBiometricIcon() {
    // Return appropriate icon based on biometric type
    // For now, use fingerprint as default
    return LucideIcons.fingerprint;
  }
}

