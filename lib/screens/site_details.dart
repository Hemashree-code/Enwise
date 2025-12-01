import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/site-details/side_details_model.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';
import '../widgets/app_header.dart';
import '../widgets/site_details_shimmer.dart';
import '../bloc/site_details/site_details_bloc.dart';
import '../bloc/site_details/site_details_event.dart';
import '../bloc/site_details/site_details_state.dart';
import '../bloc/device/device_bloc.dart';
import '../bloc/device/device_event.dart';
import '../bloc/device/device_state.dart';

// --- NEW WIDGET: SiteDetailsView ---
class SiteDetailsView extends StatelessWidget {
  const SiteDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    // SiteDetailsBloc is now provided at MainScreen level
    return _SiteDetailsViewContent();
  }
}

class _SiteDetailsViewContent extends StatefulWidget {
  const _SiteDetailsViewContent();

  @override
  State<_SiteDetailsViewContent> createState() =>
      _SiteDetailsViewContentState();
}

class _SiteDetailsViewContentState extends State<_SiteDetailsViewContent> {
  SiteDetailsModel? _cachedSiteDetails;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    print('DEBUG: SiteDetailsView - initState called');
    
    // Check if we already have cached data from bloc
    final siteDetailsBloc = context.read<SiteDetailsBloc>();
    
    // First check bloc's lastSuccessData (persistent cache)
    if (siteDetailsBloc.lastSuccessData != null) {
      _cachedSiteDetails = siteDetailsBloc.lastSuccessData;
      print('DEBUG: SiteDetailsView - Found existing data in bloc.lastSuccessData, cached it');
      _hasInitialized = true;
    } else {
      // Fallback: check current state
      final currentState = siteDetailsBloc.state;
      if (currentState is SiteDetailsSuccess) {
        _cachedSiteDetails = currentState.siteDetails;
        print('DEBUG: SiteDetailsView - Found existing SiteDetailsSuccess state, cached it');
        _hasInitialized = true;
      }
    }
    
    // Always try to fetch fresh data, but cache allows showing old data immediately
    if (!_hasInitialized) {
      _hasInitialized = true;
      // Fetch site details when view loads
      print('DEBUG: SiteDetailsView - Initializing, will fetch data...');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_cachedSiteDetails == null) {
          print('DEBUG: SiteDetailsView - No cached data, fetching...');
          context.read<SiteDetailsBloc>().add(const GetSiteDetailsRequested());
        } else {
          print('DEBUG: SiteDetailsView - Have cached data, refreshing in background...');
          // Still refresh in background to update cache
          context.read<SiteDetailsBloc>().add(const GetSiteDetailsRequested());
        }
      });
    } else {
      print('DEBUG: SiteDetailsView - Already initialized, refreshing in background...');
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<SiteDetailsBloc>().add(const GetSiteDetailsRequested());
      });
    }
    
    // Always fetch fresh device data for device status summary (no caching)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final deviceBloc = context.read<DeviceBloc>();
        print('DEBUG: SiteDetailsView - Fetching fresh device data for status summary');
        deviceBloc.add(const GetDevicesRequested());
      } catch (e) {
        print('DEBUG: SiteDetailsView - DeviceBloc not available in initState: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Always fetch fresh device data when widget builds (for device status summary)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        final deviceBloc = context.read<DeviceBloc>();
        print('DEBUG: SiteDetailsView - Fetching fresh device data on build');
        deviceBloc.add(const GetDevicesRequested());
      } catch (e) {
        print('DEBUG: SiteDetailsView - DeviceBloc not available: $e');
      }
    });
    
    return BlocListener<SiteDetailsBloc, SiteDetailsState>(
      listener: (context, state) {
        // Cache SiteDetailsSuccess state
        if (state is SiteDetailsSuccess) {
          setState(() {
            _cachedSiteDetails = state.siteDetails;
          });
        }
      },
      child: BlocBuilder<SiteDetailsBloc, SiteDetailsState>(
        builder: (context, state) {
          print('DEBUG: SiteDetailsView - BlocBuilder state: ${state.runtimeType}');
          print('DEBUG: SiteDetailsView - _cachedSiteDetails: ${_cachedSiteDetails != null ? "exists" : "null"}');
          
          // Get siteDetails - check multiple sources
          SiteDetailsModel? siteDetails;
          
          // First, check if current state is success
          if (state is SiteDetailsSuccess) {
            siteDetails = state.siteDetails;
            print('DEBUG: SiteDetailsView - Got SiteDetailsSuccess from current state');
          } 
          // Then check cached data
          else if (_cachedSiteDetails != null) {
            siteDetails = _cachedSiteDetails;
            print('DEBUG: SiteDetailsView - Using cached siteDetails');
          }
          // Finally, check bloc's lastSuccessData (bloc maintains its own cache)
          else {
            final siteDetailsBloc = context.read<SiteDetailsBloc>();
            if (siteDetailsBloc.lastSuccessData != null) {
              siteDetails = siteDetailsBloc.lastSuccessData;
              print('DEBUG: SiteDetailsView - Found data in bloc.lastSuccessData');
              // Cache it for next time
              _cachedSiteDetails = siteDetails;
            }
          }
          
          // Only show loading/error if we have NO cached data at all
          if (siteDetails == null) {
            if (state is SiteDetailsLoading || state is SiteDetailsInitial) {
              print('DEBUG: SiteDetailsView - No cached data, showing shimmer');
              return const SiteDetailsShimmer();
            }
            
            if (state is SiteDetailsError) {
              print('DEBUG: SiteDetailsView - Error state: ${state.message}');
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
                        context
                            .read<SiteDetailsBloc>()
                            .add(const GetSiteDetailsRequested());
                      },
                      child: Text('Retry', style: AppTypography.body()),
                    ),
                  ],
                ),
              );
            }
            
            // Default: show shimmer if we don't have data
            return const SiteDetailsShimmer();
          }
          
          // We have data, render the UI
          print('DEBUG: SiteDetailsView - Have data, rendering UI');
          
          // Store siteDetails in a local variable for use in nested builder
          final siteDetailsData = siteDetails;
          
          // Use BlocBuilder for DeviceBloc to get fresh data and rebuild when it changes
          return BlocBuilder<DeviceBloc, DeviceState>(
            builder: (context, deviceState) {
              // Calculate device counts based on lastPing - ONLY use current state, not cached data
              int onlineCount = 0;
              int delayedCount = 0;
              int offlineCount = 0;
              int totalDevices = 0;
              
              // ONLY use current state (fresh data), NOT cached lastSuccessData
              if (deviceState is DeviceSuccess) {
                final devicesData = deviceState.devices;
                print('DEBUG: SiteDetailsView - Using fresh device data from current state');
                
                if (devicesData.devices.isNotEmpty) {
                  totalDevices = devicesData.devices.length;
                  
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
                  print('DEBUG: SiteDetailsView - Device counts: Total=$totalDevices, Online=$onlineCount, Delayed=$delayedCount, Offline=$offlineCount');
                } else {
                  // If no device data, use the old deviceAvailablity as fallback
                  print('DEBUG: SiteDetailsView - No devices in response, using fallback');
                  totalDevices = siteDetailsData.deviceAvailablity;
                  onlineCount = siteDetailsData.deviceAvailablity;
                }
              } else {
                // If not DeviceSuccess, use fallback
                print('DEBUG: SiteDetailsView - Device state is not DeviceSuccess: ${deviceState.runtimeType}, using fallback');
                totalDevices = siteDetailsData.deviceAvailablity;
                onlineCount = siteDetailsData.deviceAvailablity;
              }
              
              // Format the expiry date
              String expiryDate = '';
              if (siteDetailsData.authExpiry.isNotEmpty) {
                expiryDate =
                    siteDetailsData.authExpiry.substring(0, 10).replaceAll('-', '/');
              }

              // Format the last fetched time (just taking the time part)
              String fetchedTime = '';
              if (siteDetailsData.lastFetchedTime != null &&
                  siteDetailsData.lastFetchedTime!.isNotEmpty) {
                if (siteDetailsData.lastFetchedTime!.length >= 16) {
                  fetchedTime = siteDetailsData.lastFetchedTime!.substring(11, 16);
                }
              }

              return ListView(
                padding: EdgeInsets.only(bottom: 100.h), // Space for nav bar
                children: [
                  const AppHeader(
                      title: "Dashboard"), // Reuse the header component

                  // --- Site Name Banner ---
                  Padding(
                    padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
                    child: Text(
                      siteDetailsData.siteName,
                      style: AppTypography.headline(
                        size: 22,
                        weight: AppTypography.fontWeightBold,
                        color: AppColors.zinc100,
                      ),
                    ),
                  ),

                  // --- Key Location/Time Indicators (Matches the row below the title in the reference UI) ---
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Wrap(
                      spacing: 12.w,
                      runSpacing: 12.h,
                      children: [
                        _buildInfoChip(LucideIcons.mapPin,
                            "${siteDetailsData.city}, ${siteDetailsData.state}"),
                        _buildInfoChip(LucideIcons.server, siteDetailsData.groupName),
                        if (expiryDate.isNotEmpty)
                          _buildInfoChip(
                              LucideIcons.calendar, "Expiry: $expiryDate"),
                        if (fetchedTime.isNotEmpty)
                          _buildInfoChip(
                              LucideIcons.clock, "Last Fetch: $fetchedTime"),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // --- Metric Cards (Matches the green boxes in the reference UI) ---
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.w,
                      mainAxisSpacing: 16.h,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _buildMetricCard(
                          title: "Total Stations",
                          value: siteDetailsData.totalMonitoringStations.toString(),
                          subtitle: "Monitoring Stations",
                          color: AppColors.emerald500,
                        ),
                        _buildMetricCard(
                          title: "Total Parameters",
                          value: siteDetailsData.totalParametersCount.toString(),
                          subtitle:
                              "PCB Connected: ${siteDetailsData.pcbParameterCount}",
                          color: AppColors.emerald500,
                        ),
                        _buildMetricCard(
                          title: "Exceeding",
                          value: siteDetailsData.totalExceedingParameters.toString(),
                          subtitle: "Exceeding Parameters",
                          color: AppColors.emerald500,
                        ),
                        _buildMetricCard(
                          title: "Data Availability",
                          value: "${siteDetailsData.dataAvailablity}%",
                          subtitle: "Overall Data Availability",
                          color: AppColors.emerald500,
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 32.h),

                  // --- Device Status Summary Card (Mimics the combined status box) ---
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Container(
                      padding: EdgeInsets.all(24.w),
                      decoration: BoxDecoration(
                        color: AppColors.zinc900,
                        border: Border.all(color: AppColors.zinc800),
                        borderRadius: BorderRadius.circular(24.r),
                        boxShadow: [
                          const BoxShadow(
                              color: Colors.black54,
                              blurRadius: 20,
                              offset: Offset(0, 10))
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Device Status Summary",
                            style: AppTypography.title(
                              color: AppColors.zinc400,
                              weight: AppTypography.fontWeightBold,
                            ),
                          ),
                          Divider(color: AppColors.zinc800, height: 24.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                totalDevices.toString(),
                                style: AppTypography.dashBoardHeadline(
                                  size: 48,
                                  weight: AppTypography.fontWeightBold,
                                  color: AppColors.emerald500,
                                  height: 1,
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildStatusRow(
                                      "Online",
                                      onlineCount,
                                      AppColors.emerald500),
                                  _buildStatusRow("Delayed", delayedCount, AppColors.amber500),
                                  _buildStatusRow("Offline", offlineCount, AppColors.rose500),
                                ],
                              )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.zinc800),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.emerald500, size: 16.sp),
          SizedBox(width: 8.w),
          Text(label,
              style: AppTypography.body1(size: 12, color: AppColors.zinc400)),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: color.withOpacity(0.3)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withOpacity(0.1),
            AppColors.zinc900.withOpacity(0.5),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,
              style: AppTypography.body1(
                  size: 12.sp,
                  color: AppColors.zinc400,
                  weight: AppTypography.fontWeightBold)),
          Text(
            value,
            style: AppTypography.display2(
              size: 28.sp,
              weight: AppTypography.fontWeightBold,
              color: color,
              height: 1.2,
            ),
          ),
          Text(
            subtitle,
            style: AppTypography.caption(size: 10, color: AppColors.zinc500),
            overflow: TextOverflow.visible,
            maxLines: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusRow(String label, int count, Color color) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Container(
              width: 8.w,
              height: 8.h,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          SizedBox(width: 8.w),
          Text(
            "$label: $count",
            style: AppTypography.body(size: 14, color: AppColors.zinc400),
          ),
        ],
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
      print('DEBUG: SiteDetailsView - Error parsing lastPing: $e');
      // If we can't parse, treat as offline
      return 'offline';
    }
  }
}
