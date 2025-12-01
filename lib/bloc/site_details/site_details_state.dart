import 'package:equatable/equatable.dart';
import '../../models/site-details/side_details_model.dart';

abstract class SiteDetailsState extends Equatable {
  const SiteDetailsState();

  @override
  List<Object?> get props => [];
}

class SiteDetailsInitial extends SiteDetailsState {
  const SiteDetailsInitial();
}

class SiteDetailsLoading extends SiteDetailsState {
  const SiteDetailsLoading();

  @override
  List<Object?> get props => [];
}

class SiteDetailsSuccess extends SiteDetailsState {
  final SiteDetailsModel siteDetails;
  const SiteDetailsSuccess(this.siteDetails);

  @override
  List<Object?> get props => [siteDetails];
}

class SiteDetailsError extends SiteDetailsState {
  final String message;
  const SiteDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

