import 'package:enwise/screens/holo_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../widgets/app_header.dart';
import '../models/device/device_response_model.dart';
import '../theme/typography.dart';
import '../theme/app_colors.dart';
import '../bloc/device/device_bloc.dart';
import '../bloc/device/device_event.dart';
import '../bloc/device/device_state.dart';

class DeviceDetailsView extends StatefulWidget {
  const DeviceDetailsView({super.key});

  @override
  State<DeviceDetailsView> createState() => _DeviceDetailsViewState();
}

class _DeviceDetailsViewState extends State<DeviceDetailsView> {
  DevicesListResponseModel? _cachedDevices;
  bool _hasInitialized = false;
  String _selectedFilter = 'All'; // 'All', 'Delayed', 'Offline'

  @override
  void initState() {
    super.initState();
    print('DEBUG: DeviceDetailsView - initState called');
  }

  @override
  Widget build(BuildContext context) {
    // Check if DeviceBloc is available first
    try {
      // Try to access the bloc - if it throws, the bloc isn't available
      BlocProvider.of<DeviceBloc>(context, listen: false);
    } catch (e) {
      // Bloc not available - return loading
      print('DEBUG: DeviceDetailsView - DeviceBloc not available: $e');
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    // Use BlocBuilder only when bloc is available
    return BlocBuilder<DeviceBloc, DeviceState>(
        builder: (context, state) {
          print('DEBUG: DeviceDetailsView - BlocBuilder state: ${state.runtimeType}');
          
          final bloc = BlocProvider.of<DeviceBloc>(context, listen: false);
          
          // Initialize on first build and fetch data
          if (!_hasInitialized) {
            _hasInitialized = true;
            
            // Check if we already have cached data from bloc
            if (bloc.lastSuccessData != null) {
              _cachedDevices = bloc.lastSuccessData;
              print('DEBUG: DeviceDetailsView - Found existing data in bloc.lastSuccessData, cached it');
            } else {
              // Fallback: check current state
              if (state is DeviceSuccess) {
                _cachedDevices = state.devices;
                print('DEBUG: DeviceDetailsView - Found existing DeviceSuccess state, cached it');
              }
            }
            
            // Always try to fetch fresh data
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                bloc.add(const GetDevicesRequested());
              }
            });
          }
          
          // Get devices - check multiple sources
          DevicesListResponseModel? devicesData;
          
          // First, check if current state is success
          if (state is DeviceSuccess) {
            devicesData = state.devices;
            _cachedDevices = devicesData;
            print('DEBUG: DeviceDetailsView - Got DeviceSuccess from current state');
          } 
          // Then check cached data
          else if (_cachedDevices != null) {
            devicesData = _cachedDevices;
            print('DEBUG: DeviceDetailsView - Using cached devices');
          }
          // Finally, check bloc's lastSuccessData
          else {
            if (bloc.lastSuccessData != null) {
              devicesData = bloc.lastSuccessData;
              _cachedDevices = devicesData;
              print('DEBUG: DeviceDetailsView - Found data in bloc.lastSuccessData');
            }
          }
          
          // Only show loading/error if we have NO cached data at all
          if (devicesData == null) {
            if (state is DeviceLoading || state is DeviceInitial) {
              print('DEBUG: DeviceDetailsView - No cached data, showing loading');
              return Center(
                child: SizedBox(
                  width: 40.w,
                  height: 40.h,
                  child: const CircularProgressIndicator(),
                ),
              );
            }
            
            if (state is DeviceError) {
              print('DEBUG: DeviceDetailsView - Error state: ${state.message}');
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.alertCircle,
                        color: AppColors.rose500, size: 48.sp),
                    SizedBox(height: 16.h),
                    Text(
                      state.message,
                      style: AppTypography.body(color: AppColors.zinc400),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 16.h),
                    ElevatedButton(
                      onPressed: () {
                        try {
                          BlocProvider.of<DeviceBloc>(context, listen: false).add(const GetDevicesRequested());
                        } catch (e) {
                          print('DEBUG: DeviceDetailsView - Cannot retry, bloc not available: $e');
                        }
                      },
                      child: Text('Retry', style: AppTypography.body()),
                    ),
                  ],
                ),
              );
            }
            
            // Default: show loading if we don't have data
            return Center(
              child: SizedBox(
                width: 40.w,
                height: 40.h,
                child: const CircularProgressIndicator(),
              ),
            );
          }
          
          // We have data, render the UI
          print('DEBUG: DeviceDetailsView - Have data, rendering UI');
          
          // Calculate device counts for HoloDeviceChart based on lastPing
          int onlineCount = 0;
          int delayedCount = 0;
          int offlineCount = 0;
          
          for (var device in devicesData.devices) {
            final deviceStatus = _getDeviceStatusFromLastPing(device.lastPing);
            if (deviceStatus == 'online') {
              onlineCount++;
            } else if (deviceStatus == 'delayed') {
              delayedCount++;
            } else {
              offlineCount++;
            }
          }

          // Filter devices based on selected filter
          final filteredDevices = _selectedFilter == 'All'
              ? devicesData.devices
              : devicesData.devices.where((device) {
                  final deviceStatus = _getDeviceStatusFromLastPing(device.lastPing);
                  if (_selectedFilter == 'Delayed') {
                    return deviceStatus == 'delayed';
                  } else if (_selectedFilter == 'Offline') {
                    return deviceStatus == 'offline';
                  }
                  return true;
                }).toList();

          return ListView(
            padding: EdgeInsets.only(bottom: 100.h),
            children: [
              const AppHeader(title: "Device Status"),
              Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  children: [
                    HoloDeviceChart(
                      online: onlineCount,
                      delayed: delayedCount,
                      offline: offlineCount,
                    ),
                    SizedBox(height: 24.h),
                    // Filter buttons
                    _buildFilterButtons(),
                    SizedBox(height: 16.h),
                    // Show filtered devices or "no data" message
                    if (filteredDevices.isEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 32.h),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                LucideIcons.inbox,
                                color: AppColors.zinc600,
                                size: 48.sp,
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                "No data available",
                                style: AppTypography.body(
                                  size: 14,
                                  color: AppColors.zinc500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...filteredDevices.map((d) => _buildDeviceCard(d)).toList(),
                  ],
                ),
              )
            ],
          );
        },
    );
  }

  Widget _buildFilterButtons() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.zinc950,
        border: Border.all(color: AppColors.zinc800),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildFilterButton('All', _selectedFilter == 'All'),
          ),
          Expanded(
            child: _buildFilterButton('Delayed', _selectedFilter == 'Delayed'),
          ),
          Expanded(
            child: _buildFilterButton('Offline', _selectedFilter == 'Offline'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String label, bool isActive) {
    // Determine border color based on filter type
    Color? borderColor;
    Color? backgroundColor;
    Color textColor;
    
    if (isActive) {
      if (label == 'Delayed') {
        borderColor = AppColors.amber500.withOpacity(0.5);
        backgroundColor = AppColors.amber500.withOpacity(0.1);
        textColor = AppColors.amber500;
      } else if (label == 'Offline') {
        borderColor = AppColors.rose500.withOpacity(0.5);
        backgroundColor = AppColors.rose500.withOpacity(0.1);
        textColor = AppColors.rose500;
      } else {
        // All
        borderColor = AppColors.emerald500.withOpacity(0.2);
        backgroundColor = AppColors.emerald900.withOpacity(0.3);
        textColor = AppColors.emerald400;
      }
    } else {
      textColor = AppColors.zinc500;
    }
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = label;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: isActive && borderColor != null
              ? Border.all(color: borderColor) 
              : null,
        ),
        child: Text(
          label,
          style: AppTypography.body1(
            size: 12,
            weight: AppTypography.fontWeightBold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  /// Get device status based on lastPing time
  /// Returns 'online', 'delayed', or 'offline'
  String _getDeviceStatusFromLastPing(String lastPing) {
    try {
      final lastPingTime = DateTime.parse(lastPing);
      final now = DateTime.now();
      final difference = now.difference(lastPingTime);
      
      final minutes = difference.inMinutes;
      final hours = difference.inHours;
      
      // Less than 5 minutes → online
      if (minutes < 5) {
        return 'online';
      }
      // 5.01 minutes to 4 hours → delayed
      else if (minutes >= 5 && hours < 4) {
        return 'delayed';
      }
      // Greater than 4 hours → offline
      else {
        return 'offline';
      }
    } catch (e) {
      print('DEBUG: DeviceDetailsView - Error parsing lastPing: $e');
      // If we can't parse, treat as offline
      return 'offline';
    }
  }

  String _formatLastPing(String lastPing) {
    try {
      final lastPingTime = DateTime.parse(lastPing);
      final now = DateTime.now();
      final difference = now.difference(lastPingTime);
      
      if (difference.inSeconds < 60) {
        return 'Last ping ${difference.inSeconds} seconds ago';
      } else if (difference.inMinutes < 60) {
        return 'Last ping ${difference.inMinutes} minutes ago';
      } else if (difference.inHours < 24) {
        return 'Last ping ${difference.inHours} hours ago';
      } else {
        return 'Last ping ${difference.inDays} days ago';
      }
    } catch (e) {
      print('DEBUG: DeviceDetailsView - Error parsing lastPing: $e');
      return 'Last ping unknown';
    }
  }

  Widget _buildDeviceCard(DeviceResponseModel device) {
    // Use lastPing to determine status instead of device.status
    final deviceStatus = _getDeviceStatusFromLastPing(device.lastPing);
    final isOnline = deviceStatus == 'online';
    final isDelayed = deviceStatus == 'delayed';
    
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        border: Border.all(color: AppColors.zinc800),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("SENSOR ID",
                        style: AppTypography.overline(
                            size: 10,
                            weight: AppTypography.fontWeightBold,
                            color: AppColors.zinc500,
                            letterSpacing: 1)),
                    SizedBox(height: 4.h),
                    Text("Sensor #${device.deviceUid}",
                        style: AppTypography.display2(
                            size: 18,
                            weight: AppTypography.fontWeightBold,
                            color: AppColors.emerald400)),
                  ],
                ),
                Container(
                  width: 12.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    color: isOnline 
                        ? AppColors.emerald500 
                        : isDelayed 
                            ? AppColors.amber500 
                            : AppColors.rose500,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: (isOnline
                                ? AppColors.emerald500
                                : isDelayed
                                    ? AppColors.amber500
                                    : AppColors.rose500)
                            .withOpacity(0.5),
                        blurRadius: 10,
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, 16.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Device Type with tag
                      Text("Device Type",
                          style: AppTypography.body2(
                              size: 11,
                              weight: AppTypography.fontWeightRegular,
                              color: AppColors.zinc500)),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(LucideIcons.cpu, 
                              color: AppColors.emerald500, size: 16.sp),
                          SizedBox(width: 8.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8.w, vertical: 4.h),
                            decoration: BoxDecoration(
                              color: AppColors.emerald500.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                  color: AppColors.emerald500.withOpacity(0.3)),
                            ),
                            child: Text(device.deviceType,
                                style: AppTypography.body(
                                    size: 12,
                                    weight: AppTypography.fontWeightMedium,
                                    color: AppColors.emerald400)),
                          ),
                        ],
                      ),
                      SizedBox(height: 16.h),
                      // Last Ping
                      Text("Reason",
                          style: AppTypography.body2(
                              size: 11,
                              weight: AppTypography.fontWeightRegular,
                              color: AppColors.zinc500)),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Icon(LucideIcons.clock,
                              color: AppColors.zinc500, size: 16.sp),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Text(_formatLastPing(device.lastPing),
                                style: AppTypography.body(
                                    size: 14,
                                    weight: AppTypography.fontWeightMedium,
                                    color: AppColors.zinc300)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (!isOnline)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
              color: AppColors.rose500.withOpacity(0.1),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.alertTriangle,
                      color: AppColors.rose500, size: 16.sp),
                  SizedBox(width: 8.w),
                  Text("CHECK CONNECTION",
                      style: AppTypography.body1(
                          size: 12,
                          weight: AppTypography.fontWeightBold,
                          color: AppColors.rose500)),
                ],
              ),
            )
        ],
      ),
    );
  }
}
