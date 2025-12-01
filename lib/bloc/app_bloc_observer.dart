import 'package:flutter_bloc/flutter_bloc.dart';
import '../data-service/exceptions/unauthorized_exception.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    super.onChange(bloc, change);
    // Log state changes in debug mode
    // print('${bloc.runtimeType} $change');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    super.onError(bloc, error, stackTrace);
    // Log errors in debug mode
    // print('${bloc.runtimeType} $error');
    
    // Global handler for 401 Unauthorized errors
    // Note: Individual blocs should catch UnauthorizedException and trigger logout
    // This observer logs it for debugging purposes
    if (error is UnauthorizedException) {
      print('DEBUG: AppBlocObserver - 401 Unauthorized detected in ${bloc.runtimeType}');
      print('DEBUG: AppBlocObserver - Individual blocs should handle this by triggering logout');
    }
  }
}


