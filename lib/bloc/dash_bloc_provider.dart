import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth/auth_bloc.dart';
import 'dashboard/dash_bloc.dart';

/// Widget that provides DashBloc with access to AuthBloc
class DashBlocProvider extends StatelessWidget {
  final Widget child;

  const DashBlocProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashBloc>(
      create: (context) {
        final authBloc = context.read<AuthBloc>();
        return DashBloc(authBloc: authBloc);
      },
      child: child,
    );
  }
}

