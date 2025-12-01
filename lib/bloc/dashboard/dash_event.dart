import 'package:equatable/equatable.dart';

abstract class DashEvent extends Equatable {
  const DashEvent();

  @override
  List<Object?> get props => [];
}

class GetRealTimeDetailsRequested extends DashEvent {
  const GetRealTimeDetailsRequested();

  @override
  List<Object?> get props => [];
}

class GetLatestStationParametersRequested extends DashEvent {
  const GetLatestStationParametersRequested();

  @override
  List<Object?> get props => [];
}

class GetStdDevTodayRequested extends DashEvent {
  const GetStdDevTodayRequested();

  @override
  List<Object?> get props => [];
}

class GetStdDev7DaysRequested extends DashEvent {
  final int stationId;
  final int stationParamId;

  const GetStdDev7DaysRequested({
    required this.stationId,
    required this.stationParamId,
  });

  @override
  List<Object?> get props => [stationId, stationParamId];
}
