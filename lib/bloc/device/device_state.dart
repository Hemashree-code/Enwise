import 'package:equatable/equatable.dart';
import '../../models/device/device_response_model.dart';

abstract class DeviceState extends Equatable {
  const DeviceState();

  @override
  List<Object?> get props => [];
}

class DeviceInitial extends DeviceState {
  const DeviceInitial();
}

class DeviceLoading extends DeviceState {
  const DeviceLoading();

  @override
  List<Object?> get props => [];
}

class DeviceSuccess extends DeviceState {
  final DevicesListResponseModel devices;
  const DeviceSuccess(this.devices);

  @override
  List<Object?> get props => [devices];
}

class DeviceError extends DeviceState {
  final String message;
  const DeviceError(this.message);

  @override
  List<Object?> get props => [message];
}




