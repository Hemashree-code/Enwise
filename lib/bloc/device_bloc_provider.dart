import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth/auth_bloc.dart';
import 'device/device_bloc.dart';

class DeviceBlocProvider extends StatelessWidget {
  final Widget child;
  const DeviceBlocProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DeviceBloc>(
      create: (context) {
        final authBloc = context.read<AuthBloc>();
        return DeviceBloc(authBloc: authBloc);
      },
      child: child,
    );
  }
}




