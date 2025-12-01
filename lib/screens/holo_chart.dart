import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart' as ThemeColors;
import '../theme/typography.dart';

class HoloDeviceChart extends StatefulWidget {
  final int online;
  final int delayed;
  final int offline;

  const HoloDeviceChart({
    super.key,
    required this.online,
    required this.delayed,
    required this.offline,
  });

  @override
  State<HoloDeviceChart> createState() => _HoloDeviceChartState();
}

class _HoloDeviceChartState extends State<HoloDeviceChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  // Default to selecting the first non-zero bar, or -1
  int _selectedIndex = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      decoration: BoxDecoration(
        color: ThemeColors.AppColors.zinc900,
        border: Border.all(color: ThemeColors.AppColors.zinc800),
        borderRadius: BorderRadius.circular(24.r),
        boxShadow: [
          const BoxShadow(
              color: Colors.black54, blurRadius: 20, offset: Offset(0, 10))
        ],
      ),
      child: Column(
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "SYSTEM STATUS",
                style: AppTypography.overline(
                  size: 12,
                  weight: AppTypography.fontWeightBold,
                  color: ThemeColors.AppColors.zinc500,
                  letterSpacing: 1.5,
                ),
              ),
              Icon(LucideIcons.cpu, color: ThemeColors.AppColors.zinc500, size: 20),
            ],
          ),

          const SizedBox(height: 40),

          // --- The Interactive 3D Chart Area ---
          LayoutBuilder(builder: (context, constraints) {
            final width = constraints.maxWidth;

            // REPLICATE PAINTER LOGIC FOR ACCURATE HIT TESTING
            final double barWidth = width * 0.15;
            final double spacing = width * 0.1;
            final double totalW = (barWidth * 3) + (spacing * 2);
            final double startX = (width - totalW) / 2;

            return GestureDetector(
              onTapUp: (details) {
                final dx = details.localPosition.dx;

                // Calculate boundaries
                final double bar1End = startX + barWidth + (spacing / 2);
                final double bar2End =
                    startX + barWidth + spacing + barWidth + (spacing / 2);

                setState(() {
                  if (dx < bar1End) {
                    _selectedIndex = 0; // Green (Left)
                  } else if (dx < bar2End) {
                    _selectedIndex = 1; // Amber (Middle)
                  } else {
                    _selectedIndex = 2; // Red (Right)
                  }
                });
              },
              child: SizedBox(
                height: 220,
                width: double.infinity,
                child: AnimatedBuilder(
                  animation: _animation,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: IsometricBarPainter(
                        online: widget.online,
                        delayed: widget.delayed,
                        offline: widget.offline,
                        progress: _animation.value,
                        selectedIndex: _selectedIndex,
                      ),
                    );
                  },
                ),
              ),
            );
          }),

          const SizedBox(height: 30),

          // --- Interactive Legend ---
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _buildDetailCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard() {
    String title = "Total Devices";
    String count = "${widget.online + widget.delayed + widget.offline}";
    Color color = ThemeColors.AppColors.zinc500;
    String sub = "Tap a bar for details";

    if (_selectedIndex == 0) {
      title = "Online Systems";
      count = "${widget.online}";
      color = ThemeColors.AppColors.emerald500;
      sub = "Operating normally";
    } else if (_selectedIndex == 1) {
      title = "Delayed Response";
      count = "${widget.delayed}";
      color = ThemeColors.AppColors.amber500;
      sub = "Check connectivity";
    } else if (_selectedIndex == 2) {
      title = "Offline / Error";
      count = "${widget.offline}";
      color = ThemeColors.AppColors.rose500;
      sub = "Immediate attention required";
    }

    return Container(
      key: ValueKey(_selectedIndex),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.bold, fontSize: 12)),
              Text(sub,
                  style: TextStyle(color: ThemeColors.AppColors.zinc500, fontSize: 10)),
            ],
          ),
          Text(
            count,
            style: AppTypography.dashBoardHeadline(
              size: 24,
              weight: AppTypography.fontWeightBold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

// --- The Painter (Unchanged logic, ensures visual alignment) ---
class IsometricBarPainter extends CustomPainter {
  final int online;
  final int delayed;
  final int offline;
  final double progress;
  final int selectedIndex;

  IsometricBarPainter({
    required this.online,
    required this.delayed,
    required this.offline,
    required this.progress,
    required this.selectedIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 40);

    // 1. Draw The "Hologram Base"
    final Paint glowPaint = Paint()
      ..shader = ui.Gradient.radial(
        center,
        size.width * 0.6,
        [ThemeColors.AppColors.cyan500.withOpacity(0.2), Colors.transparent],
      );

    canvas.drawOval(
        Rect.fromCenter(center: center, width: size.width * 0.8, height: 40),
        glowPaint);

    final Paint diskBorder = Paint()
      ..color = ThemeColors.AppColors.cyan500.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawOval(
        Rect.fromCenter(center: center, width: size.width * 0.5, height: 25),
        diskBorder);

    // 2. Draw Bars
    final int maxVal = [online, delayed, offline].reduce(math.max);
    final double maxH = size.height - 60;

    final double barWidth = size.width * 0.15;
    final double spacing = size.width * 0.1;

    final double totalW = (barWidth * 3) + (spacing * 2);
    final double startX = (size.width - totalW) / 2;

    _draw3DBar(canvas, startX, center.dy, barWidth, maxH, online, maxVal,
        ThemeColors.AppColors.emerald500, 0);
    _draw3DBar(canvas, startX + barWidth + spacing, center.dy, barWidth, maxH,
        delayed, maxVal, ThemeColors.AppColors.amber500, 1);
    _draw3DBar(canvas, startX + (barWidth + spacing) * 2, center.dy, barWidth,
        maxH, offline, maxVal, ThemeColors.AppColors.rose500, 2);
  }

  void _draw3DBar(
      Canvas canvas,
      double x,
      double bottomY,
      double width,
      double maxAvailableHeight,
      int value,
      int maxValue,
      Color color,
      int index) {
    double relativeHeight = maxValue == 0 ? 0 : (value / maxValue);
    double targetHeight = (relativeHeight * maxAvailableHeight) + 10;
    double currentHeight = targetHeight * progress;

    bool isSelected = index == selectedIndex;

    final Color frontColor = isSelected ? color : color.withOpacity(0.8);
    final Color topColor = Color.lerp(color, Colors.white, 0.4)!;
    final Color sideColor = Color.lerp(color, Colors.black, 0.3)!;

    final double depthX = width * 0.4;
    final double depthY = -width * 0.25;

    // Front Face
    final Path frontPath = Path()
      ..moveTo(x, bottomY)
      ..lineTo(x + width, bottomY)
      ..lineTo(x + width, bottomY - currentHeight)
      ..lineTo(x, bottomY - currentHeight)
      ..close();

    final Paint frontPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(x, bottomY),
        Offset(x, bottomY - currentHeight),
        [frontColor.withOpacity(0.3), frontColor],
      );

    canvas.drawPath(frontPath, frontPaint);
    canvas.drawPath(
        frontPath,
        Paint()
          ..color = frontColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);

    // Top Face
    final Path topPath = Path()
      ..moveTo(x, bottomY - currentHeight)
      ..lineTo(x + width, bottomY - currentHeight)
      ..lineTo(x + width + depthX, bottomY - currentHeight + depthY)
      ..lineTo(x + depthX, bottomY - currentHeight + depthY)
      ..close();

    canvas.drawPath(topPath, Paint()..color = topColor);

    // Side Face
    final Path sidePath = Path()
      ..moveTo(x + width, bottomY)
      ..lineTo(x + width + depthX, bottomY + depthY)
      ..lineTo(x + width + depthX, bottomY - currentHeight + depthY)
      ..lineTo(x + width, bottomY - currentHeight)
      ..close();

    canvas.drawPath(sidePath, Paint()..color = sideColor.withOpacity(0.9));

    // Label
    if (progress > 0.8) {
      final TextSpan span = TextSpan(
        text: "$value",
        style: TextStyle(
          fontFamily: AppTypography.fontFamilyPrimary,
          color: isSelected ? Colors.white : ThemeColors.AppColors.zinc500,
          fontWeight: FontWeight.bold,
          fontSize: 14,
          shadows: isSelected ? [Shadow(color: color, blurRadius: 10)] : [],
        ),
      );
      final TextPainter tp =
          TextPainter(text: span, textDirection: TextDirection.ltr);
      tp.layout();
      tp.paint(
          canvas,
          Offset(x + (width / 2) + (depthX / 2) - (tp.width / 2),
              bottomY - currentHeight + depthY - 25));
    }
  }

  @override
  bool shouldRepaint(covariant IsometricBarPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.selectedIndex != selectedIndex;
  }
}
