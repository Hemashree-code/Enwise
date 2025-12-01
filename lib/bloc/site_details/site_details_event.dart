import 'package:equatable/equatable.dart';

abstract class SiteDetailsEvent extends Equatable {
  const SiteDetailsEvent();

  @override
  List<Object?> get props => [];
}

class GetSiteDetailsRequested extends SiteDetailsEvent {
  const GetSiteDetailsRequested();

  @override
  List<Object?> get props => [];
}

