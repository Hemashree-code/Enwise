import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';
import '../models/dashboard/stddev_7days_response.dart';

class StdDev7DaysCard extends StatelessWidget {
  final StdDev7DaysResponseModel? stdDev7DaysData;
  final String? unit;
  final String? parameterName;

  const StdDev7DaysCard({
    super.key,
    required this.stdDev7DaysData,
    required this.unit,
    required this.parameterName,
  });

  /// Calculate average of 7-day stddev values
  double? _calculateAverage() {
    if (stdDev7DaysData?.data == null || stdDev7DaysData!.data!.isEmpty) {
      return null;
    }
    
    final values = stdDev7DaysData!.data!
        .where((d) => d.stddevValue != null)
        .map<double>((d) => d.stddevValue!.toDouble())
        .toList();
    
    if (values.isEmpty) return null;
    
    final sum = values.reduce((a, b) => a + b);
    return sum / values.length;
  }

  /// Generate graph data from 7-day stddev values
  List<double> _generate7DaysGraphData() {
    if (stdDev7DaysData?.data == null || stdDev7DaysData!.data!.isEmpty) {
      return <double>[];
    }
    
    final values = stdDev7DaysData!.data!
        .where((d) => d.stddevValue != null)
        .map<double>((d) => d.stddevValue!.toDouble())
        .toList();
    
    return values;
  }

  /// Calculate dynamic Y-axis range and interval based on data
  /// Returns tuple: [minY, maxY, interval]
  List<double> _calculateYAxis(List<double> values) {
    if (values.isEmpty) {
      return [0.0, 1.0, 0.25];
    }

    final double minVal = values.reduce((a, b) => a < b ? a : b);
    final double maxVal = values.reduce((a, b) => a > b ? a : b);

    if (minVal == maxVal) {
      // Flat line – give it a small range around the value
      final padding = maxVal == 0 ? 1.0 : maxVal * 0.2;
      final double minY = math.max(0, maxVal - padding);
      final maxY = maxVal + padding;
      final interval = (maxY - minY) / 4;
      return [minY, maxY, interval];
    }

    final range = maxVal - minVal;
    final double padding = range * 0.1;
    final double minY = math.max(0, minVal - padding);
    final double maxY = maxVal + padding;
    final double interval = (maxY - minY) / 4; // aim for ~5 ticks

    return [minY, maxY, interval];
  }

  /// Format date string to day number only (e.g., "24")
  String _formatDateDay(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return date.day.toString();
    } catch (e) {
      return dateStr;
    }
  }

  /// Get month name from date string (e.g., "November")
  String _getMonthName(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      final formatter = DateFormat('MMMM'); // Full month name
      return formatter.format(date);
    } catch (e) {
      return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasData = stdDev7DaysData != null && stdDev7DaysData!.data != null && stdDev7DaysData!.data!.isNotEmpty;
    final average = _calculateAverage();
    final List<double> graphData = hasData ? _generate7DaysGraphData() : <double>[];
    final List<double> yAxis =
        graphData.isNotEmpty ? _calculateYAxis(graphData) : [0.0, 1.0, 0.25];
    final double minY = yAxis[0];
    final double maxY = yAxis[1];
    final double yInterval = yAxis[2];

    return Container(
      padding: EdgeInsets.all(20.w),
       decoration: BoxDecoration(
        color: AppColors.zinc900,
         border: Border.all(color: AppColors.zinc800),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          const BoxShadow(
              color: Colors.black54, blurRadius: 20, offset: Offset(0, 10))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Legend
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Last 7 Days average',
                    style: AppTypography.title(
                      color: AppColors.zinc300,
                      weight: AppTypography.fontWeightBold,
                    ),
                  ),
                  if (!hasData)
                    Text(
                      'No Data',
                      style: AppTypography.body1(
                        color: AppColors.zinc500,
                      ),
                    ),
                ],
              ),
              if (hasData) ...[
                SizedBox(height: 8.h),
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
              ],
            ],
          ),
          SizedBox(height: 16.h),
          
          if (hasData && average != null) ...[
            // Average Value
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  average.toStringAsFixed(2),
                  style: AppTypography.display2(
                    size: 28,
                    weight: AppTypography.fontWeightBold,
                    color: AppColors.emerald400,
                  ),
                ),
                SizedBox(width: 8.w),
                if (unit != null && unit!.isNotEmpty)
                  Text(
                    unit!,
                    style: AppTypography.body(
                      color: AppColors.zinc500,
                    ),
                  ),
              ],
            ),
            SizedBox(height: 12.h),
            
            // Graph with interactive tooltips
            if (graphData.isNotEmpty && stdDev7DaysData!.data != null)
              Column(
                children: [
                  SizedBox(
                    height: 180.h,
                    child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      horizontalInterval: yInterval,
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
                                _formatDateDay(dataPoint.date),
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
                          interval: yInterval,
                          getTitlesWidget: (value, meta) {
                            // For large ranges, show fewer decimals
                            final display = (maxY - minY) > 10
                                ? value.toStringAsFixed(0)
                                : value.toStringAsFixed(1);
                            return Text(
                              display,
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
                              final dateStr = _formatDateDay(dataPoint.date);
                              final value = dataPoint.stddevValue ?? 0.0;
                              final unitStr = stdDev7DaysData!.unit ?? unit ?? '';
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
                      getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                        return spotIndexes.map((spotIndex) {
                          return TouchedSpotIndicatorData(
                            FlLine(color: AppColors.emerald400, strokeWidth: 1),
                            FlDotData(
                              getDotPainter: (spot, percent, bar, index) {
                                return FlDotCirclePainter(
                                  radius: 4.w,
                                  color: AppColors.emerald400,
                                  strokeColor: AppColors.zinc900,
                                  strokeWidth: 2,
                                );
                              },
                            ),
                          );
                        }).toList();
                      },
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
                    ),
                  ),
                ),
                  // Month name centered below X-axis
                  if (stdDev7DaysData!.data != null && stdDev7DaysData!.data!.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: 4.h),
                      child: Text(
                        _getMonthName(stdDev7DaysData!.data!.first.date),
                        style: AppTypography.caption(
                          size: 9,
                          color: AppColors.zinc600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],
              ),
          ] else ...[
            Container(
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
            ),
          ],
        ],
      ),
    );
  }
}

