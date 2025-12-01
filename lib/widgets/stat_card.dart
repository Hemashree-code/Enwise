import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/parameter.dart';
import '../models/dashboard/stddev_response.dart';
import '../models/dashboard/stddev_7days_response.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';

class StatCard extends StatelessWidget {
  final Parameter param;
  final bool isSlide;
  final bool showExpandableIndicator; // For list view to show stddev indicator
  final bool isExpanded; // Expansion state for stddev section
  final bool is7DaysExpanded; // Expansion state for 7-day section
  final StdDevData? stdDevData; // Standard deviation data
  final StdDev7DaysResponseModel? stdDev7DaysData; // 7-day standard deviation data
  final VoidCallback? onStdDevTap; // Callback for stddev section tap
  final VoidCallback? on7DaysTap; // Callback for 7-day section tap

  const StatCard({
    super.key,
    required this.param,
    required this.isSlide,
    this.showExpandableIndicator = false,
    this.isExpanded = false,
    this.is7DaysExpanded = false,
    this.stdDevData,
    this.stdDev7DaysData,
    this.onStdDevTap,
    this.on7DaysTap,
  });

  /// Generate graph data based on stddev value
  List<double> _generateStdDevGraphData(double stdDevValue) {
    final baseValue = stdDevValue;
    final points = 10;
    final data = <double>[];
    
    // Create a graph that shows variation around the stddev value
    for (int i = 0; i < points; i++) {
      // Create a wave pattern centered around stddev
      final variation = sin(i * pi / points) * 0.3 * baseValue;
      final value = (baseValue + variation).clamp(0.1, baseValue * 2);
      data.add(value);
    }
    
    return data;
  }

  /// Generate unique random chart data based on parameter ID
  List<double> _generateRandomChartData() {
    // Use parameter ID as seed to ensure consistency per parameter
    final random = Random(param.id);
    final baseValue = 2.0;
    final points = 10;
    final data = <double>[];
    
    // Generate a unique pattern for each parameter
    for (int i = 0; i < points; i++) {
      // Create variation based on parameter ID and index
      final variation = (random.nextDouble() - 0.5) * 2.0; // -1.0 to 1.0
      final trend = (sin(i * pi / points + param.id) * 0.8); // Unique sine wave pattern per param
      final noise = (random.nextDouble() - 0.5) * 0.4; // Small random noise
      final value = baseValue + trend + variation * 0.5 + noise;
      data.add(value.clamp(0.5, 4.5)); // Clamp between 0.5 and 4.5
    }
    
    return data;
  }

  /// Format time string to "9:30 PM" format
  /// Handles ISO 8601 format: "2025-11-29T20:00:00+05:30"
  String _formatTime(String? timeStr) {
    if (timeStr == null || timeStr.isEmpty) return '';
    
    try {
      // Try to parse ISO 8601 datetime format first: "2025-11-29T20:00:00+05:30"
      if (timeStr.contains('T')) {
        try {
          // Use DateTime.parse which handles ISO 8601 format with timezone
          final dateTime = DateTime.parse(timeStr);
          // Format to "9:30 PM" using intl package (h = hour without leading zero, a = AM/PM)
          final formatter = DateFormat('h:mm a');
          return formatter.format(dateTime);
        } catch (parseError) {
          // If DateTime.parse fails, try manual parsing
          print('DEBUG: DateTime.parse failed for: $timeStr, error: $parseError');
          final parts = timeStr.split('T');
          if (parts.length >= 2) {
            final timePart = parts[1]; // "20:00:00+05:30" or "20:00:00"
            // Extract just the time portion (before + or -)
            final timeOnly = timePart.split(RegExp(r'[+\-]'))[0].split('.')[0]; // "20:00:00" (remove milliseconds if present)
            final hourMin = timeOnly.split(':');
            if (hourMin.length >= 2) {
              final hour = int.parse(hourMin[0]);
              final min = hourMin[1];
              final period = hour >= 12 ? 'PM' : 'AM';
              final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
              return '$hour12:$min $period';
            }
          }
        }
      }
      
      // Try to parse different time formats
      // Format 1: "09:00 PM" or "9:00 PM"
      // Format 2: "21:00" (24-hour)
      // Format 3: "09:00" (12-hour without AM/PM)
      
      // Check if it already has AM/PM
      if (timeStr.toUpperCase().contains('AM') || timeStr.toUpperCase().contains('PM')) {
        // Parse "09:00 PM" or "9:00 PM" format
        final timeParts = timeStr.split(' ');
        if (timeParts.length >= 2) {
          final time = timeParts[0]; // "09:00" or "9:00"
          final amPm = timeParts[1].toUpperCase(); // "PM" or "AM"
          final hourMin = time.split(':');
          if (hourMin.length == 2) {
            final hour = int.parse(hourMin[0]);
            final min = hourMin[1];
            // Return in format "9:30 PM" (remove leading zero from hour)
            return '${hour}:$min $amPm';
          }
        }
      } else {
        // Try parsing as 24-hour format "21:00"
        final hourMin = timeStr.split(':');
        if (hourMin.length >= 2) {
          final hour = int.parse(hourMin[0]);
          final min = hourMin[1];
          if (hour >= 0 && hour <= 23) {
            final period = hour >= 12 ? 'PM' : 'AM';
            final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
            return '$hour12:$min $period';
          }
        }
      }
      
      // If parsing fails, return original string
      return timeStr;
    } catch (e) {
      // If any error occurs, return original string
      return timeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    // For chart data: use API data if available, otherwise generate simple chart for slide view
    List<double> normalizedData;
    if (param.chartData != null && param.chartData!.isNotEmpty) {
      // Normalize chart data for display
      final maxValue = param.chartData!.reduce((a, b) => a > b ? a : b);
      final minValue = param.chartData!.reduce((a, b) => a < b ? a : b);
      final range = maxValue - minValue;
      normalizedData = range > 0
          ? param.chartData!.map((v) => ((v - minValue) / range * 4) + 0.5).toList()
          : param.chartData!.map((v) => 2.5).toList();
    } else if (isSlide) {
      // Generate unique random chart data for slide view if no API data
      normalizedData = _generateRandomChartData();
    } else {
      normalizedData = [];
    }

    return Container(
      margin: isSlide ? EdgeInsets.zero : EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(24.w),
      height: isSlide ? 460.h : null,
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        border: Border.all(color: AppColors.zinc800),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: isSlide ? [const BoxShadow(color: Colors.black54, blurRadius: 20, offset: Offset(0, 10))] : [],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Background Glow
          Positioned(
            top: -20.h,
            right: -20.w,
            child: Container(
              width: 120.w,
              height: 120.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.emerald500.withOpacity(0.05),
              ),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: isSlide ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: param.status == 'warning' ? AppColors.amber500.withOpacity(0.1) : AppColors.emerald500.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Icon(param.icon, color: param.status == 'warning' ? AppColors.amber500 : AppColors.emerald500, size: 24.sp),
                      ),
                      SizedBox(width: 12.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            param.name,
                            style: AppTypography.body(
                              size: 14,
                              weight: AppTypography.fontWeightMedium,
                              color: AppColors.zinc400,
                            ),
                          ),
                          Text(
                            "REALTIME",
                            style: AppTypography.overline(
                              size: 10,
                              weight: AppTypography.fontWeightBold,
                              color: AppColors.zinc600,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (isSlide && param.category != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: param.category!.toLowerCase() == 'ambient' ? AppColors.emerald500.withOpacity(0.1) : param.category!.toLowerCase() == 'water' ? AppColors.amber500.withOpacity(0.1) : AppColors.zinc800,
                        border: Border.all(color: AppColors.emerald500.withOpacity(0.3)),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        param.category!,
                        style: AppTypography.body1(
                          size: 12,
                          weight: AppTypography.fontWeightBold,
                          color: param.status == 'warning' ? AppColors.amber500 : AppColors.emerald500,
                        ),
                      ),
                    )
                ],
              ),
              
              if (!isSlide) SizedBox(height: 16.h),

              // Value & Trend
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Wrap the Row in a LayoutBuilder or Container with width constraints, 
// then use FittedBox to scale the content down if it gets too wide.
// 1. Wrap in a Container/SizedBox to define the available width
SizedBox(
  width: double.infinity, 
  child: FittedBox(
    // 2. This creates the "Safety Net": it shrinks content ONLY if it overflows
    fit: BoxFit.scaleDown, 
    alignment: Alignment.centerLeft,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          param.latestValue != null 
            ? param.latestValue!.toStringAsFixed(2)
            : '0.00',
          style: AppTypography.dashBoardHeadline(
            size: isSlide ? 50.sp : 36.sp,
            weight: AppTypography.fontWeightBold,
            color: AppColors.zinc100,
            height: 1,
          ),
          maxLines: 1,
        ),
        SizedBox(width: 8.w),
        Text(
          param.unit, // This will now show "m3/hr" fully
          style: AppTypography.title(
            size: 18.sp,
            weight: AppTypography.fontWeightMedium,
            color: AppColors.zinc500,
          ),
        ),
      ],
    ),
  ),
),
                  if (param.avg15m != null) ...[
                    SizedBox(height: 8.h),
                    Text(
                      '15 Min Avg: ${param.avg15m!.toStringAsFixed(2)} ${param.unit}${param.avg15mTime != null ? ' (${_formatTime(param.avg15mTime)})' : ''}',
                      style: AppTypography.body1(
                        size: 12,
                        weight: AppTypography.fontWeightRegular,
                        color: AppColors.zinc600,
                      ),
                    ),
                  ],
                  if (param.trend.isNotEmpty) ...[
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Text(
                          "${param.trend}%",
                          style: AppTypography.body(
                            size: 14,
                            weight: AppTypography.fontWeightBold,
                            color: param.trend.contains('+') ? AppColors.emerald500 : AppColors.rose500,
                          ),
                        ),
                        SizedBox(width: 6.w),
                        Text(
                          "vs last hour",
                          style: AppTypography.body1(
                            size: 12,
                            weight: AppTypography.fontWeightRegular,
                            color: AppColors.zinc600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
              
              // Simple Aesthetic Mini Chart for Slide (always show in slide view)
              if (isSlide && normalizedData.isNotEmpty)
                SizedBox(
                  height: 60.h,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      borderData: FlBorderData(show: false),
                      // Disable touch interactions (no tooltip on tap)
                      lineTouchData: const LineTouchData(enabled: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: normalizedData.asMap().entries.map((e) => 
                            FlSpot(e.key.toDouble(), e.value)
                          ).toList(),
                          isCurved: true,
                          color: param.color.withOpacity(0.5),
                          barWidth: 2,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: true, color: param.color.withOpacity(0.1)),
                        )
                      ],
                    ),
                  ),
                ),
              
              
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _build7DaysContent() {
    final hasData = stdDev7DaysData?.data != null && stdDev7DaysData!.data!.isNotEmpty;
    
    if (!hasData) {
      return Container(
        height: 100.h,
        decoration: BoxDecoration(
          color: AppColors.zinc900,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Center(
          child: Text(
            'No 7-day standard deviation data available',
            style: AppTypography.body1(
              color: AppColors.zinc600,
            ),
          ),
        ),
      );
    }
    
    // Calculate average
    final values = stdDev7DaysData!.data!
        .where((d) => d.stddevValue != null)
        .map<double>((d) => d.stddevValue!.toDouble())
        .toList();
    final average = values.isNotEmpty ? values.reduce((a, b) => a + b) / values.length : 0.0;
    
    // Generate graph data - ensure it's List<double>
    final graphData = values;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Average Value
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              average.toStringAsFixed(2),
              style: AppTypography.display2(
                size: 24,
                weight: AppTypography.fontWeightBold,
                color: AppColors.emerald400,
              ),
            ),
            SizedBox(width: 8.w),
            if (stdDev7DaysData!.unit != null && stdDev7DaysData!.unit!.isNotEmpty)
              Text(
                stdDev7DaysData!.unit!,
                style: AppTypography.body(
                  color: AppColors.zinc500,
                ),
              ),
          ],
        ),
        SizedBox(height: 12.h),
        // Graph with interactive tooltips, axes, and legend
        if (graphData.isNotEmpty && stdDev7DaysData!.data != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Legend
              Row(
                children: [
                  Container(
                    width: 12.w,
                    height: 12.h,
                    decoration: BoxDecoration(
                      color: AppColors.emerald400,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'Standard Deviation',
                    style: AppTypography.body2(
                      size: 11,
                      color: AppColors.zinc500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 180.h,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 0.5,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: AppColors.zinc800,
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30.h,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= 0 && value.toInt() < stdDev7DaysData!.data!.length) {
                                  final dataPoint = stdDev7DaysData!.data![value.toInt()];
                                  return Text(
                                    _formatDate7DaysDay(dataPoint.date),
                                    style: AppTypography.body2(
                                      size: 10,
                                      color: AppColors.zinc500,
                                    ),
                                    textAlign: TextAlign.center,
                                  );
                                }
                                return const Text('');
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40.w,
                              interval: 0.5,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toStringAsFixed(1),
                                  style: AppTypography.body2(
                                    size: 10,
                                    color: AppColors.zinc500,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: Border.all(
                            color: AppColors.zinc800,
                            width: 1,
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          enabled: true,
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                              return touchedBarSpots.map((barSpot) {
                                final index = barSpot.x.toInt();
                                if (index >= 0 && index < stdDev7DaysData!.data!.length) {
                                  final dataPoint = stdDev7DaysData!.data![index];
                                  final dateStr = _formatDate7DaysDay(dataPoint.date);
                                  final value = dataPoint.stddevValue ?? 0.0;
                                  final unitStr = stdDev7DaysData!.unit ?? '';
                                  return LineTooltipItem(
                                    '$dateStr\n${value.toStringAsFixed(2)} $unitStr',
                                    AppTypography.body1(
                                      size: 12,
                                      color: AppColors.zinc100,
                                      weight: AppTypography.fontWeightMedium,
                                    ),
                                  );
                                }
                                return null;
                              }).toList();
                            },
                            tooltipBgColor: AppColors.zinc900,
                            tooltipRoundedRadius: 8.r,
                            tooltipPadding: EdgeInsets.all(8.w),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            spots: graphData.asMap().entries.map((e) => 
                              FlSpot(e.key.toDouble(), e.value)
                            ).toList(),
                            isCurved: true,
                            color: AppColors.emerald400,
                            barWidth: 2,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4.r,
                                  color: AppColors.emerald400,
                                  strokeWidth: 2,
                                  strokeColor: AppColors.zinc900,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.emerald400.withOpacity(0.1),
                            ),
                          )
                        ],
                        minY: 0,
                        maxY: graphData.isNotEmpty 
                          ? (graphData.reduce((a, b) => a > b ? a : b) * 1.2).ceilToDouble()
                          : 5.0,
                      ),
                    ),
                    // Month name centered below X-axis
                  ),
                   if (stdDev7DaysData!.data != null && stdDev7DaysData!.data!.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 4.h),
                        child: Text(
                          _getMonthName7Days(stdDev7DaysData!.data!.first.date),
                          style: AppTypography.caption(
                            size: 9,
                            color: AppColors.zinc600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  /// Format date string to day number only (e.g., "24")
  String _formatDate7DaysDay(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return date.day.toString();
    } catch (e) {
      return dateStr;
    }
  }

  /// Get month name from date string (e.g., "November")
  String _getMonthName7Days(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      final formatter = DateFormat('MMMM'); // Full month name
      return formatter.format(date);
    } catch (e) {
      return '';
    }
  }

  /// Format date string to short format (e.g., "24 Nov") - kept for backward compatibility
  String _formatDate7Days(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      final formatter = DateFormat('d MMM');
      return formatter.format(date);
    } catch (e) {
      return dateStr;
    }
  }
}
