import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';

class StdDevCard extends StatelessWidget {
  final double? stdDevValue;
  final String? unit;
  final String? parameterName;

  const StdDevCard({
    super.key,
    required this.stdDevValue,
    required this.unit,
    required this.parameterName,
  });

  /// Generate graph data based on stddev value
  List<double> _generateStdDevGraphData() {
    if (stdDevValue == null) return [];

    final baseValue = stdDevValue!;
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

  @override
  Widget build(BuildContext context) {
    final hasData = stdDevValue != null;
    final graphData = hasData ? _generateStdDevGraphData() : [];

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
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Standard Deviation',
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
          SizedBox(height: 16.h),

          if (hasData) ...[
            // Value
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  stdDevValue!.toStringAsFixed(2),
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

            // Graph
            if (graphData.isNotEmpty)
              SizedBox(
                height: 80.h,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineTouchData: const LineTouchData(enabled: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: graphData
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value))
                            .toList(),
                        isCurved: true,
                        color: AppColors.emerald400,
                        barWidth: 2,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: AppColors.emerald400.withOpacity(0.1),
                        ),
                      )
                    ],
                  ),
                ),
              ),
          ] else ...[
            Container(
              height: 80.h,
              decoration: BoxDecoration(
                color: AppColors.zinc900,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Center(
                child: Text(
                  'No standard deviation data available',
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
