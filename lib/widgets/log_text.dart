import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_colors.dart';
import '../theme/typography.dart';

class LogText extends StatelessWidget {
  final String time;
  final String msg;
  final Color color;

  const LogText({super.key, required this.time, required this.msg, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: RichText(
        text: TextSpan(
          style: AppTypography.body1(
            size: 12,
            weight: AppTypography.fontWeightRegular,
            color: color,
          ),
          children: [
            TextSpan(
              text: "[$time] ",
              style: AppTypography.body1(
                size: 12,
                weight: AppTypography.fontWeightRegular,
                color: color == AppColors.amber500 ? AppColors.amber500 : AppColors.emerald600,
              ),
            ),
            TextSpan(text: msg),
          ],
        ),
      ),
    );
  }
}


