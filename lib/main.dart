import 'package:enwise/data-service/local_storage.dart';
import 'package:enwise/data-service/pdf_storage_service.dart';
import 'package:enwise/data-service/biometric_preference.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'theme/app_colors.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/dash_bloc_provider.dart';
import 'bloc/app_bloc_observer.dart';
import 'app_runner.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize LocalStorage (which initializes Hive)
  await LocalStorage.init();
  
  // Initialize BiometricPreference
  await BiometricPreference.init();
  
  // Initialize PDF storage service
  await PdfStorageService.init();
  
  // Set up BlocObserver for debugging (logs all bloc state changes)
  Bloc.observer = AppBlocObserver();
  
  runApp(const EnwiseApp());
}

// --- MAIN APP WIDGET ---
class EnwiseApp extends StatelessWidget {
  const EnwiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Initialize all blocs here - AuthBloc must be first
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc()..add(const AuthCheckStatus()),
        ),
        // Add more bloc providers here as needed
      ],
      child: DashBlocProvider(
        child: ScreenUtilInit(
          designSize: const Size(375, 812), // iPhone X size as reference
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'Enwise',
              theme: ThemeData.dark().copyWith(
                scaffoldBackgroundColor: AppColors.zinc950,
                // Use the default dark text theme to avoid runtime font fetching
                textTheme: ThemeData.dark().textTheme,
                colorScheme: const ColorScheme.dark(
                  primary: AppColors.emerald500,
                  surface: AppColors.zinc900,
                ),
              ),
              home: const AppRunner(),
            );
          },
        ),
      ),
    );
  }
}
