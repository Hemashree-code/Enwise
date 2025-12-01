import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data-service/device/device_service.dart';
import '../../data-service/exceptions/unauthorized_exception.dart';
import '../../models/device/device_response_model.dart';
import '../auth/auth_bloc.dart';
import '../auth/auth_event.dart';
import 'device_event.dart';
import 'device_state.dart';

class DeviceBloc extends Bloc<DeviceEvent, DeviceState> {
  final AuthBloc? authBloc; // Optional AuthBloc for triggering logout on 401
  DevicesListResponseModel? _lastSuccessData; // Keep last success data

  DeviceBloc({this.authBloc}) : super(const DeviceInitial()) {
    on<GetDevicesRequested>(_onGetDevicesRequested);
  }

  // Getter to access last success data
  DevicesListResponseModel? get lastSuccessData => _lastSuccessData;

  Future<void> _onGetDevicesRequested(
    GetDevicesRequested event,
    Emitter<DeviceState> emit,
  ) async {
    print('DEBUG: DeviceBloc - _onGetDevicesRequested event received');
    // Only emit loading if we don't have cached data - this allows showing cached data while loading
    if (_lastSuccessData == null) {
      emit(const DeviceLoading());
      print('DEBUG: DeviceBloc - Emitted DeviceLoading state (no cached data)');
    } else {
      print('DEBUG: DeviceBloc - Have cached data, skipping loading state');
    }
    try {
      print('DEBUG: DeviceBloc - Calling DeviceService.getDevices');
      final devices = await DeviceService.getDevices();
      print('DEBUG: DeviceBloc - Service call successful, emitting success state');
      _lastSuccessData = devices; // Cache the success data
      emit(DeviceSuccess(devices));
    } on UnauthorizedException catch (e) {
      print('DEBUG: DeviceBloc - UnauthorizedException caught: $e');
      if (authBloc != null) {
        print('DEBUG: DeviceBloc - Triggering logout via AuthBloc');
        authBloc!.add(const AuthLogoutRequested());
      }
      emit(DeviceError('Session expired. Please login again.'));
    } catch (e, stackTrace) {
      print('DEBUG: DeviceBloc - ERROR: $e');
      print('DEBUG: DeviceBloc - Stack trace: $stackTrace');
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      print('DEBUG: DeviceBloc - Emitting error state with message: $errorMessage');
      emit(DeviceError(errorMessage));
    }
  }
}




