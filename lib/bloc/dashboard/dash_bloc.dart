import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data-service/dashboard/dash_service.dart';
import '../../data-service/exceptions/unauthorized_exception.dart';
import '../../models/dashboard/real_site_details.dart';

import 'dash_event.dart';
import 'dash_state.dart';
import '../auth/auth_bloc.dart';
import '../auth/auth_event.dart';

class DashBloc extends Bloc<DashEvent, DashState> {
  final AuthBloc? authBloc; // Optional AuthBloc for triggering logout on 401
  DashRealTimeDetailsModel? _lastSuccessData; // Keep last success data

  DashBloc({this.authBloc}) : super(const DashInitial()) {
    on<GetRealTimeDetailsRequested>(_onGetRealTimeDetailsRequested);
    on<GetLatestStationParametersRequested>(_onGetLatestStationParametersRequested);
    on<GetStdDevTodayRequested>(_onGetStdDevTodayRequested);
    on<GetStdDev7DaysRequested>(_onGetStdDev7DaysRequested);
  }
  
  // Getter to access last success data
  DashRealTimeDetailsModel? get lastSuccessData => _lastSuccessData;

  Future<void> _onGetRealTimeDetailsRequested(
    GetRealTimeDetailsRequested event,
    Emitter<DashState> emit,
  ) async {
    print('DEBUG: DashBloc - _onGetRealTimeDetailsRequested event received');
    // Only emit loading if we don't have cached data - this allows showing cached data while loading
    if (_lastSuccessData == null) {
    emit(const RealTimeDetailsLoading());
      print('DEBUG: DashBloc - Emitted RealTimeDetailsLoading state (no cached data)');
    } else {
      print('DEBUG: DashBloc - Have cached data, skipping loading state');
    }
    try {
      print('DEBUG: DashBloc - Calling DashService.getRealTimeDetails');
      final realTimeDetails = await DashService.getRealTimeDetails();
      print('DEBUG: DashBloc - Service call successful, emitting success state');
      _lastSuccessData = realTimeDetails; // Cache the success data
    emit(RealTimeDetailsSuccess(realTimeDetails));
    } on UnauthorizedException catch (e) {
      print('DEBUG: DashBloc - 401 Unauthorized detected: ${e.message}');
      // Trigger logout via AuthBloc if available
      if (authBloc != null) {
        print('DEBUG: DashBloc - Triggering logout via AuthBloc');
        authBloc!.add(const AuthLogoutRequested());
      }
      emit(RealTimeDetailsError('Session expired. Please login again.'));
    } catch (e, stackTrace) {
      print('DEBUG: DashBloc - ERROR: $e');
      print('DEBUG: DashBloc - Stack trace: $stackTrace');
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      print('DEBUG: DashBloc - Emitting error state with message: $errorMessage');
      emit(RealTimeDetailsError(errorMessage));
    }
  }

  Future<void> _onGetLatestStationParametersRequested(
    GetLatestStationParametersRequested event,
    Emitter<DashState> emit,
  ) async {
    print('DEBUG: DashBloc - _onGetLatestStationParametersRequested event received');
    emit(const LatestStationParametersLoading());
    try {
      print('DEBUG: DashBloc - Calling DashService.getLatestStationParameters');
      final latestParams = await DashService.getLatestStationParameters();
      print('DEBUG: DashBloc - Latest params service call successful, emitting success state');
      emit(LatestStationParametersSuccess(latestParams));
    } on UnauthorizedException catch (e) {
      print('DEBUG: DashBloc - 401 Unauthorized detected: ${e.message}');
      if (authBloc != null) {
        print('DEBUG: DashBloc - Triggering logout via AuthBloc');
        authBloc!.add(const AuthLogoutRequested());
      }
      emit(LatestStationParametersError('Session expired. Please login again.'));
    } catch (e, stackTrace) {
      print('DEBUG: DashBloc - ERROR: $e');
      print('DEBUG: DashBloc - Stack trace: $stackTrace');
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      print('DEBUG: DashBloc - Emitting error state with message: $errorMessage');
      emit(LatestStationParametersError(errorMessage));
    }
  }

  Future<void> _onGetStdDevTodayRequested(
    GetStdDevTodayRequested event,
    Emitter<DashState> emit,
  ) async {
    print('DEBUG: DashBloc - _onGetStdDevTodayRequested event received');
    try {
      print('DEBUG: DashBloc - Calling DashService.getStdDevToday');
      final stdDevData = await DashService.getStdDevToday();
      print('DEBUG: DashBloc - StdDev service call successful, emitting success state');
      emit(StdDevTodaySuccess(stdDevData));
    } on UnauthorizedException catch (e) {
      print('DEBUG: DashBloc - 401 Unauthorized detected: ${e.message}');
      if (authBloc != null) {
        print('DEBUG: DashBloc - Triggering logout via AuthBloc');
        authBloc!.add(const AuthLogoutRequested());
      }
      emit(StdDevTodayError('Session expired. Please login again.'));
    } catch (e, stackTrace) {
      print('DEBUG: DashBloc - ERROR: $e');
      print('DEBUG: DashBloc - Stack trace: $stackTrace');
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      print('DEBUG: DashBloc - Emitting error state with message: $errorMessage');
      emit(StdDevTodayError(errorMessage));
    }
  }

  Future<void> _onGetStdDev7DaysRequested(
    GetStdDev7DaysRequested event,
    Emitter<DashState> emit,
  ) async {
    print('DEBUG: DashBloc - _onGetStdDev7DaysRequested event received');
    print('DEBUG: DashBloc - Station ID: ${event.stationId}, Station Param ID: ${event.stationParamId}');
    try {
      print('DEBUG: DashBloc - Calling DashService.getStdDev7Days');
      final stdDev7DaysData = await DashService.getStdDev7Days(
        event.stationId,
        event.stationParamId,
      );
      print('DEBUG: DashBloc - StdDev7Days service call successful, emitting success state');
      emit(StdDev7DaysSuccess(stdDev7DaysData));
    } on UnauthorizedException catch (e) {
      print('DEBUG: DashBloc - 401 Unauthorized detected: ${e.message}');
      if (authBloc != null) {
        print('DEBUG: DashBloc - Triggering logout via AuthBloc');
        authBloc!.add(const AuthLogoutRequested());
      }
      emit(StdDev7DaysError('Session expired. Please login again.'));
    } catch (e, stackTrace) {
      print('DEBUG: DashBloc - ERROR: $e');
      print('DEBUG: DashBloc - Stack trace: $stackTrace');
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      print('DEBUG: DashBloc - Emitting error state with message: $errorMessage');
      emit(StdDev7DaysError(errorMessage));
    }
  }
}