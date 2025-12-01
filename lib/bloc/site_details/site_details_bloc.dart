import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data-service/site_details/site_details_service.dart';
import '../../data-service/exceptions/unauthorized_exception.dart';
import '../../models/site-details/side_details_model.dart';
import '../auth/auth_bloc.dart';
import '../auth/auth_event.dart';
import 'site_details_event.dart';
import 'site_details_state.dart';

class SiteDetailsBloc extends Bloc<SiteDetailsEvent, SiteDetailsState> {
  final AuthBloc _authBloc;
  SiteDetailsModel? _lastSuccessData; // Keep last success data

  SiteDetailsBloc({required AuthBloc authBloc}) 
      : _authBloc = authBloc, 
        super(const SiteDetailsInitial()) {
    on<GetSiteDetailsRequested>(_onGetSiteDetailsRequested);
  }
  
  // Getter to access last success data
  SiteDetailsModel? get lastSuccessData => _lastSuccessData;

  Future<void> _onGetSiteDetailsRequested(
    GetSiteDetailsRequested event,
    Emitter<SiteDetailsState> emit,
  ) async {
    print('DEBUG: SiteDetailsBloc - _onGetSiteDetailsRequested event received');
    // Only emit loading if we don't have cached data - this allows showing cached data while loading
    if (_lastSuccessData == null) {
      emit(const SiteDetailsLoading());
      print('DEBUG: SiteDetailsBloc - Emitted SiteDetailsLoading state (no cached data)');
    } else {
      print('DEBUG: SiteDetailsBloc - Have cached data, skipping loading state');
    }
    try {
      print('DEBUG: SiteDetailsBloc - Calling SiteDetailsService.getSiteDetails');
      final siteDetails = await SiteDetailsService.getSiteDetails();
      print('DEBUG: SiteDetailsBloc - Service call successful, emitting success state');
      _lastSuccessData = siteDetails; // Cache the success data
      emit(SiteDetailsSuccess(siteDetails));
    } on UnauthorizedException catch (e) {
      print('DEBUG: SiteDetailsBloc - UnauthorizedException caught: $e');
      _authBloc.add(const AuthLogoutRequested());
      emit(SiteDetailsError('Session expired. Please login again.'));
    } catch (e, stackTrace) {
      print('DEBUG: SiteDetailsBloc - ERROR: $e');
      print('DEBUG: SiteDetailsBloc - Stack trace: $stackTrace');
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      print('DEBUG: SiteDetailsBloc - Emitting error state with message: $errorMessage');
      emit(SiteDetailsError(errorMessage));
    }
  }
}

