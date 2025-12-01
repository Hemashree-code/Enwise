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
import '../data-service/biometric_preference.dart';
import '../data-service/biometric/biometric_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;
  String _biometricTypeName = 'Biometric';

  @override
  void initState() {
    super.initState();
    _checkBiometricStatus();
  }

  Future<void> _checkBiometricStatus() async {
    // Check if biometric is enabled
    final isEnabled = BiometricPreference.isBiometricEnabled();
    
    // Check if biometric is available on device
    final isAvailable = await BiometricService.isAvailable();
    
    if (isAvailable) {
      final availableBiometrics = await BiometricService.getAvailableBiometrics();
      if (availableBiometrics.isNotEmpty) {
        _biometricTypeName = BiometricService.getBiometricTypeName(availableBiometrics.first);
      }
    }

    setState(() {
      _biometricEnabled = isEnabled;
      _biometricAvailable = isAvailable;
    });
  }

  void _handleLogin() {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both username and password'),
          backgroundColor: AppColors.rose500,
        ),
      );
      return;
    }

    // Dispatch login event to Bloc
    final authBloc = context.read<AuthBloc>();
    print('DEBUG: Dispatching AuthLoginRequested event for user: $username');
    authBloc.add(
      AuthLoginRequested(username: username, password: password),
    );
  }

  Future<void> _handleBiometricLogin() async {
    // Check if biometric is available
    if (!_biometricAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Biometric authentication is not available on this device'),
          backgroundColor: AppColors.rose500,
        ),
      );
      return;
    }

    // Authenticate using biometric
    final success = await BiometricService.authenticate(
      localizedReason: 'Please authenticate to login to Enwise',
    );

    if (success) {
      // If biometric authentication succeeds, trigger login with stored credentials
      final authBloc = context.read<AuthBloc>();
      authBloc.add(const AuthBiometricLoginRequested());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Biometric authentication failed'),
          backgroundColor: AppColors.rose500,
        ),
      );
    }
  }

  Future<void> _showEnableBiometricDialog(String username, String password) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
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
            'Would you like to enable biometric login? You can use $_biometricTypeName to login next time.',
            style: AppTypography.body(
              size: 14,
              color: AppColors.zinc400,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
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
                // Enable biometric
                final authBloc = context.read<AuthBloc>();
                authBloc.add(
                  AuthBiometricEnabled(
                    username: username,
                    password: password,
                  ),
                );
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Biometric login enabled'),
                    backgroundColor: AppColors.emerald500,
                  ),
                );
                // Update local state
                setState(() {
                  _biometricEnabled = true;
                });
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

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: LoginScreen - AuthBloc accessible');
    
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        print('DEBUG: LoginScreen - Auth state changed: ${state.runtimeType}');
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.rose500,
            ),
          );
        }
        
        // After successful login, if biometric is not enabled and available, show dialog
        if (state is AuthBiometricVerified) {
          final username = _usernameController.text.trim();
          final password = _passwordController.text.trim();
          
          // Only show dialog if biometric is not enabled, biometric is available, and we have credentials
          if (!_biometricEnabled && _biometricAvailable && username.isNotEmpty && password.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _showEnableBiometricDialog(username, password);
            });
          }
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final isLoading = state is AuthLoading;
          print('DEBUG: LoginScreen - Current state: ${state.runtimeType}, isLoading: $isLoading');
          
          return _buildLoginContent(context, isLoading);
        },
      ),
    );
  }

  Widget _buildLoginContent(BuildContext context, bool isLoading) {
    return Scaffold(
      backgroundColor: AppColors.zinc950,
      body: Stack(
        children: [
          // --- Ambient Background Effects ---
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

          // --- Main Content ---
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo / Brand
                  Center(
                    child: Container(
                      width: 64.w,
                      height: 64.h,
                      decoration: BoxDecoration(
                        color: AppColors.zinc900,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(color: AppColors.zinc800),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.emerald500.withOpacity(0.2),
                            blurRadius: 20,
                            offset: Offset(0, 10.h),
                          )
                        ],
                      ),
                      child: Image.asset('assets/logo/app_logo.png', width: 32.w, height: 32.h),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text(
                    "WELCOME BACK",
                    textAlign: TextAlign.center,
                    style: AppTypography.overline(
                      size: 12,
                      weight: AppTypography.fontWeightBold,
                      color: AppColors.emerald500,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    "Log in to Enwise",
                    textAlign: TextAlign.center,
                    style: AppTypography.headline(
                      size: 28,
                      weight: AppTypography.fontWeightBold,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  SizedBox(height: 48.h),

                  // Username Input
                  _buildLabel("Username"),
                  SizedBox(height: 8.h),
                  _buildInputField(
                    controller: _usernameController,
                    hint: "username",
                    icon: LucideIcons.user,
                    isLoading: isLoading,
                  ),
                  
                  SizedBox(height: 24.h),

                  // Password Input
                  _buildLabel("Password"),
                  SizedBox(height: 8.h),
                  _buildInputField(
                    controller: _passwordController,
                    hint: "••••••••",
                    icon: LucideIcons.lock,
                    isPassword: true,
                    isLoading: isLoading,
                  ),

                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Contact Admin at support@enwise.in'),
                            backgroundColor: AppColors.rose500,
                          ),
                        );
                      },
                      child: Text(
                        "Forgot Password?",
                        style: AppTypography.body1(
                          size: 12,
                          weight: AppTypography.fontWeightRegular,
                          color: AppColors.zinc500,
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Login Button
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isLoading ? null : () {
                        print('DEBUG: Sign In button tapped');
                        _handleLogin();
                      },
                      borderRadius: BorderRadius.circular(16.r),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 56.h,
                      decoration: BoxDecoration(
                          color: isLoading ? AppColors.zinc800 : AppColors.emerald500,
                        borderRadius: BorderRadius.circular(16.r),
                          boxShadow: isLoading ? [] : [
                          BoxShadow(
                            color: AppColors.emerald500.withOpacity(0.25),
                            blurRadius: 20,
                            offset: Offset(0, 10.h),
                          )
                        ],
                      ),
                      child: Center(
                          child: isLoading
                          ? SizedBox(
                              width: 24.w, 
                              height: 24.h, 
                              child: CircularProgressIndicator(color: AppColors.zinc950, strokeWidth: 2.5)
                            )
                          : Text(
                              "Sign In",
                              style: AppTypography.title(
                                size: 16,
                                weight: AppTypography.fontWeightBold,
                                color: AppColors.zinc950,
                                ),
                              ),
                            ),
                      ),
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // Biometric Login Button (if enabled)
                  if (_biometricEnabled && _biometricAvailable) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: AppColors.zinc800,
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: Text(
                            'OR',
                            style: AppTypography.body(
                              size: 12,
                              color: AppColors.zinc500,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            color: AppColors.zinc800,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24.h),
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isLoading ? null : _handleBiometricLogin,
                        borderRadius: BorderRadius.circular(16.r),
                        child: Container(
                          height: 56.h,
                          decoration: BoxDecoration(
                            color: AppColors.zinc900,
                            borderRadius: BorderRadius.circular(16.r),
                            border: Border.all(color: AppColors.zinc800),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                LucideIcons.fingerprint,
                                color: AppColors.emerald500,
                                size: 24.sp,
                              ),
                              SizedBox(width: 12.w),
                              Text(
                                'Login with $_biometricTypeName',
                                style: AppTypography.title(
                                  size: 16,
                                  weight: AppTypography.fontWeightBold,
                                  color: AppColors.emerald500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 32.h),
                  ] else if (_biometricAvailable && !_biometricEnabled) ...[
                    // Show option to enable biometric if available but not enabled
                    SizedBox(height: 16.h),
                    TextButton(
                      onPressed: () {
                        // Show info about enabling biometric
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Enable biometric login after your first successful login'),
                            backgroundColor: AppColors.zinc800,
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            LucideIcons.fingerprint,
                            color: AppColors.zinc500,
                            size: 16.sp,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            'Enable $_biometricTypeName login',
                            style: AppTypography.body(
                              size: 12,
                              color: AppColors.zinc500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: AppTypography.overline(
        size: 11,
        weight: AppTypography.fontWeightBold,
        color: AppColors.zinc500,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint, 
    required IconData icon, 
    bool isPassword = false,
    bool isLoading = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.zinc800),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscurePassword : false,
        enabled: !isLoading,
        style: AppTypography.body(
          size: 14,
          weight: AppTypography.fontWeightRegular,
          color: Colors.white,
        ),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: AppTypography.body(
            size: 14,
            weight: AppTypography.fontWeightRegular,
            color: AppColors.zinc500,
          ),
          border: InputBorder.none,
          prefixIcon: Icon(icon, color: AppColors.zinc500, size: 20.sp),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                    color: AppColors.zinc500,
                    size: 20.sp,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                )
              : null,
          contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        ),
      ),
    );
  }
}
