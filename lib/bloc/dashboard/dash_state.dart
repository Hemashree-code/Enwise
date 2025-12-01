import 'package:equatable/equatable.dart';
import '../../models/dashboard/real_site_details.dart';
import '../../models/dashboard/latest_station_parameters.dart';
import '../../models/dashboard/stddev_response.dart';
import '../../models/dashboard/stddev_7days_response.dart';


abstract class DashState extends Equatable {
  const DashState();

  @override
  List<Object?> get props => [];
}

class DashInitial extends DashState {
  const DashInitial();
}

class RealTimeDetailsLoading extends DashState {
  const RealTimeDetailsLoading();

  @override
  List<Object?> get props => [];
}

class RealTimeDetailsSuccess extends DashState {
  final DashRealTimeDetailsModel realTimeDetails;
  const RealTimeDetailsSuccess(this.realTimeDetails);

  @override
  List<Object?> get props => [realTimeDetails];
}

class RealTimeDetailsError extends DashState {
  final String message;
  const RealTimeDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

class LatestStationParametersLoading extends DashState {
  const LatestStationParametersLoading();

  @override
  List<Object?> get props => [];
}

class LatestStationParametersSuccess extends DashState {
  final LatestStationParametersModel latestParams;
  const LatestStationParametersSuccess(this.latestParams);

  @override
  List<Object?> get props => [latestParams];
}

class LatestStationParametersError extends DashState {
  final String message;
  const LatestStationParametersError(this.message);

  @override
  List<Object?> get props => [message];
}

class StdDevTodaySuccess extends DashState {
  final StdDevResponseModel stdDevData;
  const StdDevTodaySuccess(this.stdDevData);

  @override
  List<Object?> get props => [stdDevData];
}

class StdDevTodayError extends DashState {
  final String message;
  const StdDevTodayError(this.message);

  @override
  List<Object?> get props => [message];
}

class StdDev7DaysSuccess extends DashState {
  final StdDev7DaysResponseModel stdDev7DaysData;
  const StdDev7DaysSuccess(this.stdDev7DaysData);

  @override
  List<Object?> get props => [stdDev7DaysData];
}

class StdDev7DaysError extends DashState {
  final String message;
  const StdDev7DaysError(this.message);

  @override
  List<Object?> get props => [message];
}