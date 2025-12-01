import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth/auth_bloc.dart';
import 'site_details/site_details_bloc.dart';

class SiteDetailsBlocProvider extends StatelessWidget {
  final Widget child;
  const SiteDetailsBlocProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SiteDetailsBloc>(
      create: (context) {
        final authBloc = context.read<AuthBloc>();
        return SiteDetailsBloc(authBloc: authBloc);
      },
      child: child,
    );
  }
}

