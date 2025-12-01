import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import 'parameter.dart';
import 'device.dart';

// final List<Parameter> parameters = [
//   Parameter(
//     id: 1,
//     name: 'Effluent pH',
//     value: '7.4',
//     unit: 'pH',
//     status: 'normal',
//     icon: LucideIcons.droplets,
//     trend: '+0.1',
//     color: AppColors.emerald400,
//     avg15m: 7.35,
//     avg15mTime: '09:00 PM',
//     category: 'Water',
//     isEditable: true,
//   ),
//   Parameter(
//     id: 2,
//     name: 'COD Level',
//     value: '145',
//     unit: 'mg/L',
//     status: 'warning',
//     icon: LucideIcons.activity,
//     trend: '+12',
//     color: AppColors.amber500,
//     avg15m: 143.5,
//     avg15mTime: '09:00 PM',
//     category: 'Water',
//     isEditable: true,
//   ),
//   Parameter(
//     id: 3,
//     name: 'BOD Level',
//     value: '28',
//     unit: 'mg/L',
//     status: 'normal',
//     icon: LucideIcons.activity,
//     trend: '-2',
//     color: AppColors.emerald400,
//     avg15m: 28.5,
//     avg15mTime: '09:00 PM',
//     category: 'Water',
//     isEditable: true,
//   ),
//   Parameter(
//     id: 4,
//     name: 'TSS',
//     value: '42',
//     unit: 'mg/L',
//     status: 'normal',
//     icon: LucideIcons.wind,
//     trend: '-5',
//     color: Colors.blueAccent,
//     avg15m: 43.2,
//     avg15mTime: '09:00 PM',
//     category: 'Water',
//     isEditable: true,
//   ),
//   Parameter(
//     id: 5,
//     name: 'Flow Rate',
//     value: '12.5',
//     unit: 'm3/hr',
//     status: 'normal',
//     icon: LucideIcons.zap,
//     trend: '+0.5',
//     color: AppColors.emerald400,
//     avg15m: 12.3,
//     avg15mTime: '09:00 PM',
//     category: 'Water',
//     isEditable: true,
//   ),
// ];

final List<Device> devices = [
  Device(id: 'EW2526073', type: 'U 1', location: 'Outlet A', status: 'online', lastPing: '1 min ago', battery: '98%'),
  Device(id: 'EW2526074', type: 'Flow Meter', location: 'Inlet B', status: 'online', lastPing: '45 sec ago', battery: '100%'),
  Device(id: 'EW2526088', type: 'Air Sensor', location: 'Chimney 1', status: 'offline', lastPing: '2 hrs ago', battery: '12%'),
];


