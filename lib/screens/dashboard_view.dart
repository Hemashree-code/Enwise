// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:lucide_icons/lucide_icons.dart';
// import '../widgets/app_header.dart';
// import '../theme/typography.dart';
// import '../widgets/stat_card.dart';
// import '../models/parameter.dart';
// import '../models/dashboard/real_site_details.dart';
// import '../models/dashboard/latest_station_parameters.dart';
// import '../models/dashboard/stddev_response.dart';
// import '../models/dashboard/stddev_7days_response.dart';
// import '../widgets/stddev_card.dart';
// import '../widgets/stddev_7days_card.dart';
// import '../theme/app_colors.dart';
// import '../bloc/dashboard/dash_bloc.dart';
// import '../bloc/dashboard/dash_event.dart';
// import '../bloc/dashboard/dash_state.dart';

// class DashboardView extends StatefulWidget {
//   const DashboardView({super.key});

//   @override
//   State<DashboardView> createState() => _DashboardViewState();
// }

// class _DashboardViewState extends State<DashboardView> {
//   // Track expanded stations
//   final Map<int, bool> _expandedStations = {};
//   // Track view mode for each station
//   final Map<int, String> _stationViewModes = {};
//   // Track active slide for each station
//   final Map<int, int> _stationActiveSlides = {};
//   // Page controllers for each station
//   final Map<int, PageController> _stationPageControllers = {};
//   // Latest station parameters map (stationParamId -> LatestStationParameter)
//   final Map<int, LatestStationParameter> _latestParamsMap = {};
//   // StdDev map: key = "$stationId_$stationParamId", value = StdDevData
//   final Map<String, StdDevData> _stdDevMap = {};
//   // StdDev 7Days map: key = "$stationId_$stationParamId", value = StdDev7DaysResponseModel
//   final Map<String, StdDev7DaysResponseModel> _stdDev7DaysMap = {};
//   // Cache real-time details to persist across state changes
//   DashRealTimeDetailsModel? _cachedRealTimeDetails;

//   @override
//   void initState() {
//     super.initState();
//     print('DEBUG: DashboardView - initState called');

//     // Always fetch fresh data - no caching
//     print('DEBUG: DashboardView - Initializing, will fetch fresh data...');
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       print('DEBUG: DashboardView - Fetching fresh data from APIs...');
//       // Always fetch fresh data
//       context.read<DashBloc>().add(const GetRealTimeDetailsRequested());
//       context.read<DashBloc>().add(const GetLatestStationParametersRequested());
//       context.read<DashBloc>().add(const GetStdDevTodayRequested());
//     });
//   }

//   @override
//   void dispose() {
//     // Dispose all page controllers
//     for (var controller in _stationPageControllers.values) {
//       controller.dispose();
//     }
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<DashBloc, DashState>(
//       listener: (context, state) {
//         print('DEBUG: DashboardView - BlocListener received state: ${state.runtimeType}');

//         // Always process RealTimeDetailsSuccess - no caching, just store for current render
//         if (state is RealTimeDetailsSuccess) {
//           print('DEBUG: DashboardView - RealTimeDetailsSuccess detected in listener');
//           setState(() {
//             _cachedRealTimeDetails = state.realTimeDetails;
//             print('DEBUG: DashboardView - Updated _cachedRealTimeDetails');
//           });
//         }

//         // Always process LatestStationParametersSuccess - store fresh data every time
//         if (state is LatestStationParametersSuccess) {
//           print('DEBUG: DashboardView - LatestStationParametersSuccess detected in listener');
//           print('DEBUG: DashboardView - Latest parameters received: ${state.latestParams.parameters?.length ?? 0}');
//           print('DEBUG: DashboardView - Full latest params: ${state.latestParams.parameters}');
//           setState(() {
//             // Clear and repopulate with fresh data
//             _latestParamsMap.clear();
//             print('DEBUG: DashboardView - Cleared _latestParamsMap, now repopulating...');

//             for (var param in state.latestParams.parameters ?? []) {
//               // Store by stationParamId - this is the key for matching with getRealTimeDetails
//               if (param.stationParamId != null) {
//                 _latestParamsMap[param.stationParamId!] = param;
//                 print('DEBUG: DashboardView - ✓ Stored param: stationParamId=${param.stationParamId}, latestValue=${param.latestValue}, unit=${param.unit}');
//               } else {
//                 print('DEBUG: DashboardView - ✗ WARNING: Skipping param with null stationParamId. This param cannot be matched!');
//                 print('DEBUG: DashboardView - Param data: parameterName=${param.parameterName}, latestValue=${param.latestValue}');
//               }
//             }

//             print('DEBUG: DashboardView - Latest params map size after storing: ${_latestParamsMap.length}');
//             print('DEBUG: DashboardView - Latest params map keys (stationParamIds): ${_latestParamsMap.keys.toList()}');
//             print('DEBUG: DashboardView - setState called, will trigger rebuild to update UI with latest values');
//           });
//         }
//         // Listen for stddev success and store in map
//         if (state is StdDevTodaySuccess) {
//           print('DEBUG: DashboardView - StdDev received: ${state.stdDevData.data?.length ?? 0}');
//           print('DEBUG: DashboardView - StdDev recordsFound: ${state.stdDevData.recordsFound}');
//           print('DEBUG: DashboardView - Full stddev data: ${state.stdDevData.data}');
//           setState(() {
//             _stdDevMap.clear();
//             for (var stdDev in state.stdDevData.data ?? []) {
//               if (stdDev.stationId != null && stdDev.stationParamId != null) {
//                 final key = '${stdDev.stationId}_${stdDev.stationParamId}';
//                 _stdDevMap[key] = stdDev;
//                 print('DEBUG: DashboardView - Stored stddev: key=$key, stationId=${stdDev.stationId}, stationParamId=${stdDev.stationParamId}, stddevToday=${stdDev.stddevToday} (type: ${stdDev.stddevToday.runtimeType})');
//               } else {
//                 print('DEBUG: DashboardView - Skipping stddev with null stationId or stationParamId: stationId=${stdDev.stationId}, stationParamId=${stdDev.stationParamId}');
//               }
//             }
//             print('DEBUG: DashboardView - StdDev map size: ${_stdDevMap.length}');
//             print('DEBUG: DashboardView - StdDev map keys: ${_stdDevMap.keys.toList()}');
//             // Force a rebuild by marking that we need to recreate parameters
//             print('DEBUG: DashboardView - setState called, will trigger rebuild');
//           });
//         }
//         // Listen for stddev 7days success and store in map
//         if (state is StdDev7DaysSuccess) {
//           print('DEBUG: DashboardView - StdDev7Days received: ${state.stdDev7DaysData.data?.length ?? 0}');
//           setState(() {
//             if (state.stdDev7DaysData.stationId != null && state.stdDev7DaysData.stationParamId != null) {
//               final key = '${state.stdDev7DaysData.stationId}_${state.stdDev7DaysData.stationParamId}';
//               _stdDev7DaysMap[key] = state.stdDev7DaysData;
//               print('DEBUG: DashboardView - StdDev7Days stored for key: $key');
//             }
//           });
//         }
//       },
//       child: BlocBuilder<DashBloc, DashState>(
//         buildWhen: (previous, current) {
//           // Always rebuild when we get latest parameters or stddev success states
//           // This ensures UI updates when data arrives even if real-time details state hasn't changed
//           if (current is LatestStationParametersSuccess ||
//               current is StdDevTodaySuccess ||
//               current is StdDev7DaysSuccess) {
//             print('DEBUG: DashboardView - buildWhen returning true for ${current.runtimeType}');
//             return true;
//           }
//           // Rebuild when we get success, error, or loading states for real-time details
//           // Also rebuild for other states if we don't have cached data
//           final shouldBuild = current is RealTimeDetailsSuccess ||
//               current is RealTimeDetailsLoading ||
//               current is RealTimeDetailsError ||
//               current is DashInitial ||
//               _cachedRealTimeDetails == null;
//           if (shouldBuild) {
//             print('DEBUG: DashboardView - buildWhen returning true for ${current.runtimeType}');
//           }
//           return shouldBuild;
//         },
//         builder: (context, state) {
//           print('DEBUG: DashboardView - BlocBuilder state: ${state.runtimeType}');
//           print('DEBUG: DashboardView - _cachedRealTimeDetails: ${_cachedRealTimeDetails != null ? "exists" : "null"}');

//           // Get realTimeDetails - check multiple sources
//           DashRealTimeDetailsModel? realTimeDetails;

//           // First, check if current state is success
//           if (state is RealTimeDetailsSuccess) {
//             realTimeDetails = state.realTimeDetails;
//             print('DEBUG: DashboardView - Got RealTimeDetailsSuccess from current state');
//           }
//           // Then check cached data
//           else if (_cachedRealTimeDetails != null) {
//             realTimeDetails = _cachedRealTimeDetails;
//             print('DEBUG: DashboardView - Using cached realTimeDetails');
//           }
//           // Finally, check bloc's lastSuccessData (bloc maintains its own cache)
//           else {
//             final dashBloc = context.read<DashBloc>();
//             if (dashBloc.lastSuccessData != null) {
//               realTimeDetails = dashBloc.lastSuccessData;
//               print('DEBUG: DashboardView - Found data in bloc.lastSuccessData');
//               // Cache it for next time
//               _cachedRealTimeDetails = realTimeDetails;
//             }
//           }

//           // If we have data, ALWAYS show it (even if loading in background)
//           if (realTimeDetails != null) {
//             print('DEBUG: DashboardView - Have data, rendering UI');
//             // Continue to render below - don't return early
//           } else {
//             // Only show loading/error if we have NO cached data at all
//             if (state is RealTimeDetailsLoading || state is DashInitial) {
//               print('DEBUG: DashboardView - No cached data, showing loading');
//               return Center(
//                 child: SizedBox(
//                   width: 40.w,
//                   height: 40.h,
//                   child: CircularProgressIndicator(),
//                 ),
//               );
//             }

//             if (state is RealTimeDetailsError) {
//               print('DEBUG: DashboardView - Error state: ${state.message}');
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(LucideIcons.alertCircle, color: AppColors.rose500, size: 48.sp),
//                     SizedBox(height: 16.h),
//                     Text(
//                       state.message,
//                       style: AppTypography.body(color: AppColors.zinc400),
//                       textAlign: TextAlign.center,
//                     ),
//                     SizedBox(height: 16.h),
//                     ElevatedButton(
//                       onPressed: () {
//                         context.read<DashBloc>().add(const GetRealTimeDetailsRequested());
//                       },
//                       child: Text('Retry', style: AppTypography.body()),
//                     ),
//                   ],
//                 ),
//               );
//             }

//             // Default: show loading if we don't have data
//             return Center(
//               child: SizedBox(
//                 width: 40.w,
//                 height: 40.h,
//                 child: CircularProgressIndicator(),
//               ),
//             );
//           }

//           // If we have realTimeDetails, render the UI
//           if (realTimeDetails != null) {
//             print('DEBUG: DashboardView - Success state received');
//             print('DEBUG: DashboardView - Site ID: ${realTimeDetails.siteId}');
//             print('DEBUG: DashboardView - Site Name: ${realTimeDetails.siteName}');

//             final stations = realTimeDetails.stations ?? [];
//             print('DEBUG: DashboardView - Number of stations: ${stations.length}');

//             if (stations.isEmpty) {
//               print('DEBUG: DashboardView - No stations available');
//               return Center(
//                 child: Text(
//                   'No stations available',
//                   style: AppTypography.body(color: AppColors.zinc400),
//                 ),
//               );
//             }

//             for (var i = 0; i < stations.length; i++) {
//               final station = stations[i];
//               print('DEBUG: DashboardView - Station $i: ID=${station.id}, Name=${station.stationName}, Expired=${station.isExpired}');
//               print('DEBUG: DashboardView - Station $i: Monitoring types count=${station.monitoringTypes?.length ?? 0}');
//             }

//             return ListView(
//             padding: EdgeInsets.only(bottom: 100.h), // Space for nav bar
//             children: [
//               const AppHeader(title: "Real Time Data"),

//               // Expandable Station List
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
//                 child: Column(
//                   children: stations.map((station) {
//                     final stationId = station.id ?? 0;
//                     final isExpanded = _expandedStations[stationId] ?? false;
//                     final viewMode = _stationViewModes[stationId] ?? 'slide';
//                     final activeSlide = _stationActiveSlides[stationId] ?? 0;

//                     // Initialize page controller if not exists
//                     if (!_stationPageControllers.containsKey(stationId)) {
//                       _stationPageControllers[stationId] = PageController();
//                     }

//                     // Get all parameters from this station
//                     print('DEBUG: DashboardView - Processing station $stationId: ${station.stationName}');
//                     final parameters = _getParametersFromStation(station, stationId);
//                     print('DEBUG: DashboardView - Station $stationId has ${parameters.length} parameters');

//                     // Pre-fetch 7-day stddev data for slide view (fetch for first parameter as example)
//                     if (parameters.isNotEmpty && parameters.first.stationParamId != null) {
//                       _fetchStdDev7Days(stationId, parameters.first.stationParamId!);
//                     }

//                     return _buildStationCard(
//                       station: station,
//                       stationId: stationId,
//                       isExpanded: isExpanded,
//                       viewMode: viewMode,
//                       activeSlide: activeSlide,
//                       parameters: parameters,
//                     );
//                   }).toList(),
//                 ),
//               ),
//             ],
//           );
//           }

//           // If we don't have cached details yet, show loading
//           if (_cachedRealTimeDetails == null) {
//             return Center(
//               child: SizedBox(
//                 width: 40.w,
//                 height: 40.h,
//                 child: CircularProgressIndicator(),
//               ),
//             );
//           }

//           // Fallback - should not reach here
//           return const SizedBox.shrink();
//         },
//       ),
//     );
//   }

//   Widget _buildStationCard({
//     required Stations station,
//     required int stationId,
//     required bool isExpanded,
//     required String viewMode,
//     required int activeSlide,
//     required List<Parameter> parameters,
//   }) {
//     return Container(
//       margin: EdgeInsets.only(bottom: 16.h),
//       decoration: BoxDecoration(
//         color: AppColors.zinc900,
//         borderRadius: BorderRadius.circular(16.r),
//         border: Border.all(
//           color: station.isExpired == true
//             ? AppColors.rose500.withOpacity(0.3)
//             : AppColors.zinc800,
//         ),
//       ),
//       child: Theme(
//         data: Theme.of(context).copyWith(
//           dividerColor: Colors.transparent,
//         ),
//         child: ExpansionTile(
//           initiallyExpanded: isExpanded,
//           onExpansionChanged: (expanded) {
//             setState(() {
//               _expandedStations[stationId] = expanded;
//             });
//           },
//           tilePadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
//           childrenPadding: EdgeInsets.only(bottom: 16.h),
//           collapsedIconColor: AppColors.zinc500,
//           iconColor: AppColors.zinc500,
//         leading: Container(
//           padding: EdgeInsets.all(8.w),
//           decoration: BoxDecoration(
//             color: station.isExpired == true
//               ? AppColors.rose500.withOpacity(0.1)
//               : AppColors.emerald500.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8.r),
//           ),
//           child: Icon(
//             station.isExpired == true ? LucideIcons.alertTriangle : LucideIcons.activity,
//             color: station.isExpired == true ? AppColors.rose500 : AppColors.emerald500,
//             size: 20.sp,
//           ),
//         ),
//         title: Text(
//           station.stationName ?? 'Unknown Station',
//           style: AppTypography.title(
//             size: 16,
//             weight: AppTypography.fontWeightBold,
//             color: AppColors.zinc100,
//           ),
//         ),
//         subtitle: station.isExpired == true
//           ? Text(
//               'Expired',
//               style: AppTypography.body1(
//                 size: 12,
//                 weight: AppTypography.fontWeightRegular,
//                 color: AppColors.rose500,
//               ),
//             )
//           : null,
//         trailing: Icon(
//           isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown,
//           color: AppColors.zinc500,
//           size: 20.sp,
//         ),
//         children: [
//           if (parameters.isEmpty)
//             Padding(
//               padding: EdgeInsets.all(24.w),
//               child: Text(
//                 'No parameters available for this station',
//                 style: AppTypography.body(
//                   size: 14,
//                   weight: AppTypography.fontWeightRegular,
//                   color: AppColors.zinc500,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             )
//           else ...[
//             // View Toggle for this station
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
//               child: Container(
//                 padding: EdgeInsets.all(4.w),
//                 decoration: BoxDecoration(
//                   color: AppColors.zinc950,
//                   border: Border.all(color: AppColors.zinc800),
//                   borderRadius: BorderRadius.circular(12.r),
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: _buildToggleButton(
//                         'Slide View',
//                         'slide',
//                         stationId,
//                         viewMode,
//                       ),
//                     ),
//                     Expanded(
//                       child: _buildToggleButton(
//                         'List View',
//                         'list',
//                         stationId,
//                         viewMode,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//             // Content based on view mode - Wrap in fixed height container
//             if (viewMode == 'slide')
//               SizedBox(
//                 height: 380.h, // Fixed height for entire slide view section
//                 child: _buildSlideView(stationId, parameters, activeSlide),
//               )
//             else
//               SizedBox(
//                 height: 380.h, // Fixed height for list view
//                 child: _buildListView(stationId, parameters),
//               ),
//           ],
//         ],
//         ),
//       ),
//     );
//   }

//   Widget _buildToggleButton(
//     String label,
//     String id,
//     int stationId,
//     String currentMode,
//   ) {
//     bool isActive = currentMode == id;
//     return GestureDetector(
//       onTap: () => setState(() {
//         _stationViewModes[stationId] = id;
//       }),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         alignment: Alignment.center,
//         padding: EdgeInsets.symmetric(vertical: 8.h),
//         decoration: BoxDecoration(
//           color: isActive ? AppColors.emerald900.withOpacity(0.3) : Colors.transparent,
//           borderRadius: BorderRadius.circular(8.r),
//           border: isActive ? Border.all(color: AppColors.emerald500.withOpacity(0.2)) : null,
//         ),
//         child: Text(
//           label,
//           style: AppTypography.body1(
//             size: 12,
//             weight: AppTypography.fontWeightBold,
//             color: isActive ? AppColors.emerald400 : AppColors.zinc500,
//           ),
//         ),
//       ),
//     );
//   }

//   /// Get stddev data for a parameter
//   StdDevData? _getStdDevForParameter(int stationId, int? stationParamId) {
//     if (stationParamId == null) {
//       print('DEBUG: DashboardView - _getStdDevForParameter: stationParamId is null');
//       return null;
//     }
//     final key = '${stationId}_$stationParamId';
//     final result = _stdDevMap[key];
//     print('DEBUG: DashboardView - _getStdDevForParameter: key=$key, found=${result != null}, stddevToday=${result?.stddevToday}');
//     return result;
//   }

//   /// Get stddev 7days data for a parameter
//   StdDev7DaysResponseModel? _getStdDev7DaysForParameter(int stationId, int? stationParamId) {
//     if (stationParamId == null) return null;
//     final key = '${stationId}_$stationParamId';
//     return _stdDev7DaysMap[key];
//   }

//   /// Fetch stddev 7days data for a parameter
//   void _fetchStdDev7Days(int stationId, int? stationParamId) {
//     if (stationParamId == null) return;

//     // Check if already fetched
//     final key = '${stationId}_$stationParamId';
//     if (_stdDev7DaysMap.containsKey(key)) {
//       print('DEBUG: DashboardView - StdDev7Days already cached for key: $key');
//       return;
//     }

//     print('DEBUG: DashboardView - Fetching StdDev7Days for stationId: $stationId, stationParamId: $stationParamId');
//     context.read<DashBloc>().add(
//       GetStdDev7DaysRequested(
//         stationId: stationId,
//         stationParamId: stationParamId,
//       ),
//     );
//   }

//   Widget _buildSlideView(
//   int stationId,
//   List<Parameter> parameters,
//   int activeSlide,
// ) {
//   return LayoutBuilder(
//     builder: (context, constraints) {
//       final double pageHeight = constraints.maxHeight - 24.h;
//       // 24.h reserved for dots; adjust if needed

//       return Column(
//         children: [
//           // PageView takes fixed height
//           SizedBox(
//             height: pageHeight,
//             child: PageView.builder(
//               controller: _stationPageControllers[stationId],
//               onPageChanged: (idx) {
//                 setState(() {
//                   _stationActiveSlides[stationId] = idx;
//                 });
//               },
//               itemCount: parameters.length,
//               itemBuilder: (context, index) {
//               final param = parameters[index];
//               final stdDev = _getStdDevForParameter(stationId, param.stationParamId);
//               final stdDev7Days = _getStdDev7DaysForParameter(stationId, param.stationParamId);

//               // Fetch 7-day data for this parameter if not already loaded
//               if (param.stationParamId != null && stdDev7Days == null) {
//                 WidgetsBinding.instance.addPostFrameCallback((_) {
//                   _fetchStdDev7Days(stationId, param.stationParamId!);
//                 });
//               }

//               return SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     StatCard(param: param, isSlide: true),
//                     SizedBox(height: 12.h),
//                     StdDevCard(
//                       stdDevValue: stdDev?.stddevToday,
//                       unit: stdDev?.unit ?? param.unit,
//                       parameterName: param.name,
//                     ),
//                     if (stdDev7Days != null) ...[
//                       SizedBox(height: 12.h),
//                       StdDev7DaysCard(
//                         stdDev7DaysData: stdDev7Days,
//                         unit: stdDev7Days.unit ?? param.unit,
//                         parameterName: param.name,
//                       ),
//                     ],
//                     SizedBox(height: 20.h),
//                   ],
//                 ),
//               );
//               },
//             ),
//           ),

//           SizedBox(height: 8.h),

//           // Dots – always same height, never affect outer height
//           Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: List.generate(parameters.length, (index) {
//               return AnimatedContainer(
//                 duration: const Duration(milliseconds: 300),
//                 margin: EdgeInsets.symmetric(horizontal: 4.w),
//                 width: activeSlide == index ? 16.w : 8.w,
//                 height: 8.h,
//                 decoration: BoxDecoration(
//                   color: activeSlide == index
//                       ? AppColors.emerald500
//                       : AppColors.zinc800,
//                   borderRadius: BorderRadius.circular(4.r),
//                 ),
//               );
//             }),
//           ),
//         ],
//       );
//     },
//   );
// }

//   Widget _buildListView(int stationId, List<Parameter> parameters) {
//     // Fixed height container with scrollable list inside
//     return SizedBox(
//       height: 380.h,
//       child: ListView.builder(
//         padding: EdgeInsets.symmetric(horizontal: 20.w),
//         itemCount: parameters.length,
//         itemBuilder: (context, index) {
//           final p = parameters[index];
//           final stdDev = _getStdDevForParameter(stationId, p.stationParamId);
//           final stdDev7Days = _getStdDev7DaysForParameter(stationId, p.stationParamId);
//           return _ExpandableParameterItem(
//             param: p,
//             stdDev: stdDev,
//             stdDev7Days: stdDev7Days,
//             stationId: stationId,
//             onFetch7Days: (sid, spid) => _fetchStdDev7Days(sid, spid),
//           );
//         },
//       ),
//     );
//   }

//   // Convert API data to Parameter model
//   List<Parameter> _getParametersFromStation(Stations station, int stationId) {
//     print('DEBUG: DashboardView - _getParametersFromStation called for station: ${station.stationName}');
//     List<Parameter> params = [];

//     if (station.monitoringTypes == null) {
//       print('DEBUG: DashboardView - Station has no monitoring types');
//       return params;
//     }

//     print('DEBUG: DashboardView - Station has ${station.monitoringTypes!.length} monitoring types');

//     // Icon mapping for different parameter types
//     final iconMap = {
//       'pH': LucideIcons.droplets,
//       'COD': LucideIcons.activity,
//       'BOD': LucideIcons.activity,
//       'TSS': LucideIcons.wind,
//       'Flow': LucideIcons.zap,
//       'Temperature': LucideIcons.thermometer,
//     };

//     for (var i = 0; i < station.monitoringTypes!.length; i++) {
//       final monitoringType = station.monitoringTypes![i];
//       print('DEBUG: DashboardView - Monitoring type $i: ${monitoringType.monitoringLabel} (ID: ${monitoringType.monitoringId})');

//       if (monitoringType.parameters == null) {
//         print('DEBUG: DashboardView - Monitoring type $i has no parameters');
//         continue;
//       }

//       print('DEBUG: DashboardView - Monitoring type $i has ${monitoringType.parameters!.length} parameters');

//       for (var j = 0; j < monitoringType.parameters!.length; j++) {
//         final param = monitoringType.parameters![j];
//         print('DEBUG: DashboardView - Parameter $j: ${param.parameterName}, Value=${param.d15mAvg}, Unit=${param.unit}');
//         // Determine status based on isExpired
//         final status = (param.isExpired == true || station.isExpired == true)
//           ? 'warning'
//           : 'normal';

//         // Get icon based on parameter name
//         IconData icon = LucideIcons.activity;
//         for (var key in iconMap.keys) {
//           if (param.parameterName?.toUpperCase().contains(key.toUpperCase()) == true) {
//             icon = iconMap[key]!;
//             break;
//           }
//         }

//         // Format value - use 15m average as current value (this is what API provides)
//         final value = param.d15mAvg != null
//           ? param.d15mAvg!.toStringAsFixed(2)
//           : 'N/A';

//         // Determine color based on status
//         final color = status == 'warning'
//           ? AppColors.amber500
//           : AppColors.emerald400;

//         // Trend - not provided by API, set empty string or calculate if we have historical data
//         // For now, we'll leave it empty since we don't have trend data from API
//         final trend = '';

//         // Chart data - API doesn't provide historical data points for charts
//         // Set to null so StatCard knows not to display mock data
//         final chartData = null;

//         // Determine category from monitoringLabel or analyserName
//         final category = monitoringType.monitoringLabel ??
//                         param.analyserName ??
//                         null;

//         // Get latest value by matching stationParamId from getRealTimeDetails with getLatestStationParameters
//         double? latestValue;
//         if (param.stationParamId != null) {
//           print('DEBUG: DashboardView - Matching: RealTime param stationParamId=${param.stationParamId}, parameterName=${param.parameterName}');
//           if (_latestParamsMap.containsKey(param.stationParamId)) {
//             final latestParam = _latestParamsMap[param.stationParamId]!;
//             latestValue = latestParam.latestValue;
//             print('DEBUG: DashboardView - ✓ MATCHED! Found latest value for stationParamId ${param.stationParamId}: $latestValue');
//           } else {
//             print('DEBUG: DashboardView - ✗ NO MATCH for stationParamId ${param.stationParamId}');
//             print('DEBUG: DashboardView - Available stationParamIds in latest params map: ${_latestParamsMap.keys.toList()}');
//           }
//         } else {
//           print('DEBUG: DashboardView - ⚠ Cannot match: param.stationParamId is null for parameter ${param.parameterName}');
//         }

//         final newParam = Parameter(
//           id: param.id ?? 0,
//           name: param.parameterName ?? 'Unknown',
//           value: latestValue != null ? latestValue.toStringAsFixed(2) : value,
//           unit: param.unit ?? '',
//           status: status,
//           icon: icon,
//           trend: trend,
//           color: color,
//           avg15m: param.d15mAvg,
//           avg15mTime: param.s15mAvgTime,
//           category: category,
//           isEditable: param.isEditable ?? false,
//           chartData: chartData,
//           stationParamId: param.stationParamId,
//           latestValue: latestValue,
//         );
//         print('DEBUG: DashboardView - Created parameter: ${newParam.name}');
//         print('DEBUG: DashboardView -   - stationParamId: ${newParam.stationParamId}');
//         print('DEBUG: DashboardView -   - value (display): ${newParam.value}');
//         print('DEBUG: DashboardView -   - latestValue: ${newParam.latestValue}');
//         print('DEBUG: DashboardView -   - avg15m: ${newParam.avg15m}');
//         print('DEBUG: DashboardView -   - unit: ${newParam.unit}');
//         params.add(newParam);
//       }
//     }

//     print('DEBUG: DashboardView - Total parameters created: ${params.length}');
//     return params;
//   }
// }

// // Expandable list item widget for parameters with stddev
// class _ExpandableParameterItem extends StatefulWidget {
//   final Parameter param;
//   final StdDevData? stdDev;
//   final StdDev7DaysResponseModel? stdDev7Days;
//   final int stationId;
//   final Function(int stationId, int stationParamId)? onFetch7Days;

//   const _ExpandableParameterItem({
//     required this.param,
//     required this.stdDev,
//     required this.stationId,
//     this.stdDev7Days,
//     this.onFetch7Days,
//   });

//   @override
//   State<_ExpandableParameterItem> createState() => _ExpandableParameterItemState();
// }

// class _ExpandableParameterItemState extends State<_ExpandableParameterItem> {
//   bool _isStdDevExpanded = false;
//   bool _is7DaysExpanded = false;

//   @override
//   Widget build(BuildContext context) {
//     return StatCard(
//       param: widget.param,
//       isSlide: false,
//       showExpandableIndicator: true,
//       isExpanded: _isStdDevExpanded,
//       is7DaysExpanded: _is7DaysExpanded,
//       stdDevData: widget.stdDev,
//       stdDev7DaysData: widget.stdDev7Days,
//       onStdDevTap: () {
//         setState(() {
//           if (_isStdDevExpanded) {
//             _isStdDevExpanded = false;
//             _is7DaysExpanded = false; // Close 7-day when closing stddev
//           } else {
//             _isStdDevExpanded = true;
//             _is7DaysExpanded = false; // Close 7-day when opening stddev
//           }
//         });
//       },
//       on7DaysTap: () {
//         setState(() {
//           if (_is7DaysExpanded) {
//             _is7DaysExpanded = false;
//           } else {
//             _is7DaysExpanded = true;
//             _isStdDevExpanded = false; // Close stddev when opening 7-day
//             if (widget.param.stationParamId != null && widget.stdDev7Days == null) {
//               // Fetch 7-day data if not already loaded
//               widget.onFetch7Days?.call(widget.stationId, widget.param.stationParamId!);
//             }
//           }
//         });
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/parameter.dart';
import '../models/dashboard/real_site_details.dart';
import '../models/dashboard/latest_station_parameters.dart';
import '../models/dashboard/stddev_response.dart';
import '../models/dashboard/stddev_7days_response.dart';
import '../theme/app_colors.dart';
import '../widgets/app_header.dart';
import '../widgets/stat_card.dart';
import '../widgets/stddev_7days_card.dart';
import '../bloc/dashboard/dash_bloc.dart';
import '../bloc/dashboard/dash_event.dart';
import '../bloc/dashboard/dash_state.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView>
    with SingleTickerProviderStateMixin {
  String viewMode = 'slide'; // 'slide' or 'list'
  String? selectedStation;
  int activeSlide = 0;
  String listSearchTerm = '';
  String stationSearchTerm = ''; // Search term for station selector
  final PageController _pageController = PageController();

  // Store API data
  List<String> stationNames = [];
  List<Parameter> parameters = [];
  DashRealTimeDetailsModel? realTimeDetails;

  // Maps to store latest parameters and stddev data
  final Map<int, LatestStationParameter> _latestParamsMap = {};
  final Map<String, StdDevData> _stdDevMap =
      {}; // key = "$stationId_$stationParamId"
  final Map<String, StdDev7DaysResponseModel> _stdDev7DaysMap =
      {}; // key = "$stationId_$stationParamId"

  // Track current parameter for chart (in slide view)
  Parameter? _currentParameterForChart;
  bool _isLatestParamsLoading = false;
  late final AnimationController _dotsController;

  @override
  void initState() {
    super.initState();
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
    // Fetch data from all APIs
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashBloc>().add(const GetRealTimeDetailsRequested());
      context.read<DashBloc>().add(const GetLatestStationParametersRequested());
      context.read<DashBloc>().add(const GetStdDevTodayRequested());
    });
  }

  @override
  void dispose() {
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<DashBloc, DashState>(
      listener: (context, state) {
        // Handle RealTimeDetailsSuccess
        if (state is RealTimeDetailsSuccess) {
          setState(() {
            realTimeDetails = state.realTimeDetails;
            _updateDataFromApi(state.realTimeDetails);
          });
        }

        // Handle LatestStationParameters loading/success/error
        if (state is LatestStationParametersLoading) {
          setState(() {
            _isLatestParamsLoading = true;
          });
        } else if (state is LatestStationParametersSuccess) {
          setState(() {
            _isLatestParamsLoading = false;
            _latestParamsMap.clear();
            for (var param in state.latestParams.parameters ?? []) {
              if (param.stationParamId != null) {
                _latestParamsMap[param.stationParamId!] = param;
              }
            }
            // Update parameters with latest values
            if (realTimeDetails != null) {
              _updateDataFromApi(realTimeDetails!);
            }
          });
        } else if (state is LatestStationParametersError) {
          setState(() {
            _isLatestParamsLoading = false;
          });
        }

        // Handle StdDevTodaySuccess - store in map by stationId_stationParamId
        if (state is StdDevTodaySuccess) {
          setState(() {
            _stdDevMap.clear();
            for (var stdDev in state.stdDevData.data ?? []) {
              if (stdDev.stationId != null && stdDev.stationParamId != null) {
                final key = '${stdDev.stationId}_${stdDev.stationParamId}';
                _stdDevMap[key] = stdDev;
              }
            }
            // Update parameters with stddev data
            if (realTimeDetails != null) {
              _updateDataFromApi(realTimeDetails!);
            }
          });
        }

        // Handle StdDev7DaysSuccess - store in map by stationId_stationParamId
        if (state is StdDev7DaysSuccess) {
          setState(() {
            if (state.stdDev7DaysData.stationId != null &&
                state.stdDev7DaysData.stationParamId != null) {
              final key =
                  '${state.stdDev7DaysData.stationId}_${state.stdDev7DaysData.stationParamId}';
              _stdDev7DaysMap[key] = state.stdDev7DaysData;
            }
          });
        }
      },
      child: BlocBuilder<DashBloc, DashState>(
        builder: (context, state) {
          if (state is RealTimeDetailsLoading && stationNames.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is RealTimeDetailsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(LucideIcons.alertCircle,
                      color: AppColors.rose500, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: const TextStyle(color: AppColors.zinc400),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context
                          .read<DashBloc>()
                          .add(const GetRealTimeDetailsRequested());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Use cached data if available
          if (realTimeDetails != null && stationNames.isEmpty) {
            _updateDataFromApi(realTimeDetails!);
          }

          // Set default selected station if not set
          if (selectedStation == null && stationNames.isNotEmpty) {
            selectedStation = stationNames[0];
          }

          // Filter logic
          final slideParameters = selectedStation != null
              ? parameters.where((p) => p.station == selectedStation).toList()
              : <Parameter>[];
          final listFilteredStations = stationNames
              .where(
                  (s) => s.toLowerCase().contains(listSearchTerm.toLowerCase()))
              .toList();

          // Debug: Print slide parameters count
          if (viewMode == 'slide') {
            print(
                'DEBUG: DashboardView - Slide view: selectedStation=$selectedStation, slideParameters.length=${slideParameters.length}, totalParameters=${parameters.length}');
          }

          // Initialize current parameter for chart when data is available
          if (viewMode == 'slide' && slideParameters.isNotEmpty) {
            // Check if current parameter is still valid or needs to be reset
            if (_currentParameterForChart == null ||
                !slideParameters.contains(_currentParameterForChart) ||
                _currentParameterForChart!.station != selectedStation) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _currentParameterForChart = slideParameters[0];
                    activeSlide = 0;
                    // Fetch initial data for first parameter
                    final param = slideParameters[0];
                    final stationId = _getStationIdFromName(param.station);
                    if (param.stationParamId != null && stationId != null) {
                      context.read<DashBloc>().add(
                            GetStdDev7DaysRequested(
                              stationId: stationId,
                              stationParamId: param.stationParamId!,
                            ),
                          );
                    }
                  });
                }
              });
            }
          }

          final content = ListView(
            padding: const EdgeInsets.only(bottom: 100),
            children: [
              const AppHeader(title: "Dashboard"),

              // View Toggle
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.zinc900,
                    border: Border.all(color: AppColors.zinc800),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                          child: _buildToggleButton('Slide View', 'slide')),
                      Expanded(child: _buildToggleButton('List View', 'list')),
                    ],
                  ),
                ),
              ),

              // Main Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: viewMode == 'slide'
                    ? _buildSlideView(slideParameters)
                    : _buildListView(listFilteredStations),
              ),

              // Std Deviation Chart - Only show in slide view
              if (viewMode == 'slide') ...[
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                  child: _buildChartCard(),
                ),

                // Std Dev List - Only show in slide view
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "TODAY'S DEVIATION",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.zinc400,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.zinc900,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.zinc800),
                        ),
                        child: _stdDevMap.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(24),
                                child: Center(
                                  child: Text(
                                    "No deviation data available",
                                    style: TextStyle(color: AppColors.zinc500),
                                  ),
                                ),
                              )
                            : Column(
                                children: _stdDevMap.values.map((stdDev) {
                                  final isWarning =
                                      stdDev.stddevToday != null &&
                                          stdDev.stddevToday! > 10;
                                  return _buildDevItem(
                                    stdDev.stationName ?? 'Unknown',
                                    stdDev.parameterName ?? 'Unknown',
                                    stdDev.stddevToday ?? 0.0,
                                    isWarning
                                        ? AppColors.amber500
                                        : AppColors.emerald500,
                                  );
                                }).toList(),
                              ),
                      )
                    ],
                  ),
                ),
              ],
            ],
          );

          // Show blocking loader only while latest station parameters are loading
          // and we don't yet have any latest values mapped.
          return Stack(
            children: [
              content,
              if (_isLatestParamsLoading && _latestParamsMap.isEmpty)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.4),
                    child: Center(
                      child: Container(
                        width: 120,
                        height: 140,
                        decoration: BoxDecoration(
                          color: AppColors.zinc900,
                          border: Border.all(color: AppColors.zinc800),
                          borderRadius: BorderRadius.circular(12.r),
                          boxShadow: [
                            const BoxShadow(
                                color: Colors.black54,
                                blurRadius: 20,
                                offset: Offset(0, 10))
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // App logo
                            SizedBox(
                              width: 56,
                              height: 56,
                              child: Image.asset('assets/logo/app_logo.png'),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: 36,
                              height: 12,
                              child: AnimatedBuilder(
                                animation: _dotsController,
                                builder: (context, _) {
                                  final t = _dotsController.value;
                                  final active = ((t * 3).floor()) % 3;
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(3, (index) {
                                      final isActive = index == active;
                                      return AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 3),
                                        width: isActive ? 6 : 4,
                                        height: isActive ? 6 : 4,
                                        decoration: BoxDecoration(
                                          color: isActive
                                              ? AppColors.zinc600
                                              : AppColors.zinc400
                                                  .withOpacity(0.6),
                                          shape: BoxShape.circle,
                                        ),
                                      );
                                    }),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _updateDataFromApi(DashRealTimeDetailsModel data) {
    stationNames.clear();
    parameters.clear();

    if (data.stations == null || data.stations!.isEmpty) {
      return;
    }

    // Extract station names
    for (var station in data.stations!) {
      if (station.stationName != null) {
        stationNames.add(station.stationName!);
      }
    }

    // Convert API data to Parameter model
    final iconMap = {
      'pH': LucideIcons.droplets,
      'COD': LucideIcons.activity,
      'BOD': LucideIcons.activity,
      'TSS': LucideIcons.wind,
      'Flow': LucideIcons.zap,
      'Temperature': LucideIcons.thermometer,
      'ORP': LucideIcons.activity,
      'Pressure': LucideIcons.activity,
    };

    for (var station in data.stations!) {
      final stationName = station.stationName ?? 'Unknown Station';

      if (station.monitoringTypes == null) continue;

      for (var monitoringType in station.monitoringTypes!) {
        if (monitoringType.parameters == null) continue;

        for (var param in monitoringType.parameters!) {
          // Determine status
          final status = (param.isExpired == true || station.isExpired == true)
              ? 'warning'
              : 'normal';

          // Get icon
          IconData icon = LucideIcons.activity;
          final paramName = param.parameterName?.toUpperCase() ?? '';
          for (var key in iconMap.keys) {
            if (paramName.contains(key.toUpperCase())) {
              icon = iconMap[key]!;
              break;
            }
          }

          // Get latest value by matching stationParamId
          double? latestValue;
          if (param.stationParamId != null &&
              _latestParamsMap.containsKey(param.stationParamId)) {
            latestValue = _latestParamsMap[param.stationParamId]!.latestValue;
          }

          // Format value - prefer latestValue over d15mAvg
          final value = latestValue != null
              ? latestValue.toStringAsFixed(2)
              : (param.d15mAvg != null
                  ? param.d15mAvg!.toStringAsFixed(2)
                  : 'N/A');

          // Determine color
          final color =
              status == 'warning' ? AppColors.amber500 : AppColors.emerald400;

          // Create Parameter
          final parameter = Parameter(
            id: param.id ?? 0,
            station: stationName,
            name: param.parameterName ?? 'Unknown',
            value: value,
            unit: param.unit ?? '',
            status: status,
            icon: icon,
            trend: '', // API doesn't provide trend
            color: color,
            avg15m: param.d15mAvg,
            avg15mTime: param.s15mAvgTime,
            category: monitoringType.monitoringLabel,
            isEditable: param.isEditable ?? false,
            chartData: null,
            stationParamId: param.stationParamId,
            latestValue: latestValue,
          );

          parameters.add(parameter);
        }
      }
    }
  }

  /// Get stddev 7days data for a parameter
  StdDev7DaysResponseModel? _getStdDev7DaysForParameter(
      int? stationId, int? stationParamId) {
    if (stationId == null || stationParamId == null) return null;
    final key = '${stationId}_$stationParamId';
    return _stdDev7DaysMap[key];
  }

  /// Get station ID from station name
  int? _getStationIdFromName(String? stationName) {
    if (stationName == null || realTimeDetails?.stations == null) return null;
    for (var station in realTimeDetails!.stations!) {
      if (station.stationName == stationName) {
        return station.id;
      }
    }
    return null;
  }

  Widget _buildToggleButton(String label, String id) {
    bool isActive = viewMode == id;
    return GestureDetector(
      onTap: () => setState(() => viewMode = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.emerald900.withOpacity(0.3)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isActive
              ? Border.all(color: AppColors.emerald500.withOpacity(0.2))
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? AppColors.emerald400 : AppColors.zinc500,
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  Widget _buildSlideView(List<Parameter> params) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("SELECT STATION",
            style: TextStyle(
                color: AppColors.zinc500,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1)),
        const SizedBox(height: 8),
        // Dropdown Simulator
        GestureDetector(
          onTap: _showStationSelector,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.zinc900,
              border: Border.all(color: AppColors.zinc800),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(selectedStation ?? 'Select Station',
                    style: const TextStyle(color: AppColors.zinc100)),
                const Icon(LucideIcons.chevronDown,
                    color: AppColors.zinc500, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        if (params.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                "No data found",
                style: const TextStyle(color: AppColors.zinc500),
              ),
            ),
          )
        else ...[
          SizedBox(
            height: 500, // Increased height to accommodate the card
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (idx) {
                setState(() {
                  activeSlide = idx;
                  // Update current parameter for chart
                  if (idx < params.length) {
                    _currentParameterForChart = params[idx];
                    // Fetch 7-day data for this parameter
                    final param = params[idx];
                    final stationId = _getStationIdFromName(param.station);
                    if (param.stationParamId != null && stationId != null) {
                      // Always fetch fresh data when sliding
                      context.read<DashBloc>().add(
                            GetStdDev7DaysRequested(
                              stationId: stationId,
                              stationParamId: param.stationParamId!,
                            ),
                          );
                    }
                  }
                });
              },
              itemCount: params.length,
              itemBuilder: (context, index) {
                final param = params[index];
                final stationId = _getStationIdFromName(param.station);
                final stdDev7Days = _getStdDev7DaysForParameter(
                    stationId, param.stationParamId);

                // Fetch 7-day data if not already loaded (for initial load)
                if (param.stationParamId != null &&
                    stdDev7Days == null &&
                    stationId != null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    context.read<DashBloc>().add(
                          GetStdDev7DaysRequested(
                            stationId: stationId,
                            stationParamId: param.stationParamId!,
                          ),
                        );
                  });
                }

                // Set initial parameter for chart on first load
                if (index == 0 && _currentParameterForChart == null) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    setState(() {
                      _currentParameterForChart = param;
                    });
                  });
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StatCard(param: param, isSlide: true),
                    ],
                  ),
                );
              },
            ),
          ),
          // const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () {
                  if (activeSlide > 0) {
                    _pageController.previousPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut);
                  }
                },
                icon: const Icon(LucideIcons.chevronLeft,
                    color: AppColors.zinc400),
                style: IconButton.styleFrom(backgroundColor: AppColors.zinc900),
              ),
              Row(
                children: List.generate(params.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: activeSlide == index ? 16 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: activeSlide == index
                          ? AppColors.emerald500
                          : AppColors.zinc800,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
              IconButton(
                onPressed: () {
                  if (activeSlide < params.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOut,
                    );
                    // onPageChanged will handle the update
                  }
                },
                icon: const Icon(LucideIcons.chevronRight,
                    color: AppColors.zinc400),
                style: IconButton.styleFrom(backgroundColor: AppColors.zinc900),
              ),
            ],
          ),
        ]
      ],
    );
  }

  void _showStationSelector() {
    if (stationNames.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No stations available'),
          backgroundColor: AppColors.rose500,
        ),
      );
      return;
    }

    // Reset search term when opening
    stationSearchTerm = '';

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.zinc900,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          // Filter stations based on search term
          final filteredStations = stationNames
              .where((s) =>
                  s.toLowerCase().contains(stationSearchTerm.toLowerCase()))
              .toList();

          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Select Station",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        // Search field
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.zinc950,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.zinc800),
                          ),
                          child: TextField(
                            style: const TextStyle(color: AppColors.zinc100),
                            onChanged: (value) {
                              setModalState(() {
                                stationSearchTerm = value;
                              });
                            },
                            decoration: InputDecoration(
                              icon: const Icon(LucideIcons.search,
                                  color: AppColors.zinc500, size: 20),
                              border: InputBorder.none,
                              hintText: "Search Station...",
                              hintStyle:
                                  const TextStyle(color: AppColors.zinc600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Station list
                  Flexible(
                    child: filteredStations.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.all(24),
                            child: Center(
                              child: Text(
                                "No stations found",
                                style: TextStyle(color: AppColors.zinc500),
                              ),
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            itemCount: filteredStations.length,
                            itemBuilder: (context, index) {
                              final s = filteredStations[index];
                              return ListTile(
                                title: Text(
                                  s,
                                  style: TextStyle(
                                    color: (selectedStation ?? '') == s
                                        ? AppColors.emerald500
                                        : AppColors.zinc300,
                                  ),
                                ),
                                onTap: () {
                                  setState(() {
                                    selectedStation = s;
                                    activeSlide = 0;
                                    stationSearchTerm = '';
                                    // Reset current parameter for chart when station changes
                                    _currentParameterForChart = null;
                                  });
                                  Navigator.pop(context);
                                },
                                trailing: (selectedStation ?? '') == s
                                    ? const Icon(LucideIcons.check,
                                        color: AppColors.emerald500)
                                    : null,
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildListView(List<String> stations) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: AppColors.zinc900,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.zinc800),
          ),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            onChanged: (val) => setState(() => listSearchTerm = val),
            decoration: const InputDecoration(
              icon:
                  Icon(LucideIcons.search, color: AppColors.zinc500, size: 20),
              border: InputBorder.none,
              hintText: "Search Station...",
              hintStyle: TextStyle(color: AppColors.zinc600),
            ),
          ),
        ),
        const SizedBox(height: 24),
        ...stations.map((station) {
          final pList = parameters.where((p) => p.station == station).toList();
          if (pList.isEmpty) return const SizedBox.shrink();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          color: AppColors.emerald500,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                                color: AppColors.emerald500.withOpacity(0.5),
                                blurRadius: 8)
                          ])),
                  const SizedBox(width: 8),
                  Text(station,
                      style: const TextStyle(
                          color: AppColors.zinc400,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5)),
                ],
              ),
              const SizedBox(height: 16),
              ...pList.map((p) => StatCard(param: p, isSlide: false)),
              const SizedBox(height: 24),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildChartCard() {
    // Get 7-day data for current parameter in slide view
    StdDev7DaysResponseModel? currentParamData;

    if (_currentParameterForChart != null) {
      final stationId =
          _getStationIdFromName(_currentParameterForChart!.station);
      currentParamData = _getStdDev7DaysForParameter(
          stationId, _currentParameterForChart!.stationParamId);
    }

    // If no current parameter data, fall back to aggregated data
    final chartData = currentParamData ?? _createAggregated7DaysData();

    return StdDev7DaysCard(
      stdDev7DaysData: chartData,
      unit: currentParamData?.unit ??
          _getCommonUnit() ??
          _currentParameterForChart?.unit,
      parameterName: _currentParameterForChart?.name ?? 'Average',
    );
  }

  /// Create aggregated StdDev7DaysResponseModel from all parameters
  StdDev7DaysResponseModel? _createAggregated7DaysData() {
    if (_stdDev7DaysMap.isEmpty) return null;

    // Get the first data to use as template for dates
    final firstData = _stdDev7DaysMap.values.first;
    if (firstData.data == null || firstData.data!.isEmpty) return null;

    // Collect all data points by day index
    final Map<int, List<double>> dayData = {};
    final List<String?> dates = [];

    // Initialize dates from first dataset
    for (var dataPoint in firstData.data!) {
      dates.add(dataPoint.date);
    }

    // Collect values for each day across all parameters
    for (var stdDev7Days in _stdDev7DaysMap.values) {
      if (stdDev7Days.data == null) continue;

      for (int i = 0; i < stdDev7Days.data!.length && i < dates.length; i++) {
        final dataPoint = stdDev7Days.data![i];
        if (dataPoint.stddevValue != null) {
          dayData.putIfAbsent(i, () => []).add(dataPoint.stddevValue!);
        }
      }
    }

    // Calculate average for each day and create data points
    final List<StdDev7DaysData> aggregatedDataPoints = [];
    for (int day = 0; day < dates.length; day++) {
      double? avgValue;
      if (dayData.containsKey(day) && dayData[day]!.isNotEmpty) {
        final sum = dayData[day]!.reduce((a, b) => a + b);
        avgValue = sum / dayData[day]!.length;
      }

      aggregatedDataPoints.add(StdDev7DaysData(
        date: dates[day],
        stddevValue: avgValue,
      ));
    }

    // Create aggregated model
    return StdDev7DaysResponseModel(
      siteId: firstData.siteId,
      siteName: firstData.siteName,
      stationId: null, // Aggregated across all stations
      stationName: 'All Stations',
      stationParamId: null, // Aggregated across all parameters
      parameterName: 'Average',
      unit: _getCommonUnit(),
      fromDate: firstData.fromDate,
      toDate: firstData.toDate,
      recordsFound: aggregatedDataPoints.length,
      data: aggregatedDataPoints,
    );
  }

  /// Get common unit from available data (or empty if mixed)
  String? _getCommonUnit() {
    if (_stdDev7DaysMap.isEmpty) return null;

    String? commonUnit;
    for (var stdDev7Days in _stdDev7DaysMap.values) {
      if (stdDev7Days.unit != null && stdDev7Days.unit!.isNotEmpty) {
        if (commonUnit == null) {
          commonUnit = stdDev7Days.unit;
        } else if (commonUnit != stdDev7Days.unit) {
          // Mixed units, return null
          return null;
        }
      }
    }
    return commonUnit;
  }

  Widget _buildDevItem(
      String stationNme, String name, double val, Color color) {
    bool isWarning = val > 10;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.zinc800))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  style: const TextStyle(
                      color: AppColors.zinc300, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(stationNme,
                  style: const TextStyle(
                      color: AppColors.zinc600, fontWeight: FontWeight.w500)),
            ],
          ),
          Row(
            children: [
              Text("±$val",
                  style: TextStyle(
                      fontFamily: 'monospace',
                      color:
                          isWarning ? AppColors.amber500 : AppColors.emerald500,
                      fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Container(
                width: 4,
                height: 32,
                decoration: BoxDecoration(
                    color:
                        (isWarning ? AppColors.amber500 : AppColors.emerald500)
                            .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2)),
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                    heightFactor: (val * 5).clamp(0, 100) / 100,
                    child: Container(
                        decoration: BoxDecoration(
                            color: isWarning
                                ? AppColors.amber500
                                : AppColors.emerald500,
                            borderRadius: BorderRadius.circular(2)))),
              )
            ],
          )
        ],
      ),
    );
  }
}
