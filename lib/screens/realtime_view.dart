// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import '../widgets/app_header.dart';
// import '../widgets/log_text.dart';
// import '../models/mock_data.dart';
// import '../theme/app_colors.dart';
// import '../theme/typography.dart';

// class RealTimeView extends StatelessWidget {
//   const RealTimeView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return ListView(
//       padding: EdgeInsets.only(bottom: 100.h),
//       children: [
//         const AppHeader(title: "Real Time Data"),
        
//         Padding(
//            padding: EdgeInsets.all(24.w),
//            child: Column(
//              children: [
//                Row(
//                  children: [
//                    Stack(
//                      alignment: Alignment.center,
//                      children: [
//                        Container(width: 12.w, height: 12.h, decoration: BoxDecoration(color: AppColors.emerald400.withOpacity(0.5), shape: BoxShape.circle)),
//                        Container(width: 6.w, height: 6.h, decoration: BoxDecoration(color: AppColors.emerald500, shape: BoxShape.circle)),
//                      ],
//                    ),
//                    SizedBox(width: 8.w),
//                    Text("Live Feed • Updated 2s ago", style: AppTypography.body1(size: 12, weight: AppTypography.fontWeightRegular, color: AppColors.zinc400)),
//                  ],
//                ),
//                SizedBox(height: 16.h),
               
//                ...parameters.map((p) => Container(
//                  margin: EdgeInsets.only(bottom: 12.h),
//                  padding: EdgeInsets.all(20.w),
//                  decoration: BoxDecoration(
//                    color: AppColors.zinc900,
//                    border: Border(
//                      top: BorderSide(color: AppColors.zinc800),
//                      right: BorderSide(color: AppColors.zinc800),
//                      bottom: BorderSide(color: AppColors.zinc800),
//                      left: BorderSide(color: AppColors.emerald600, width: 4.w),
//                    ),
//                    borderRadius: BorderRadius.only(topRight: Radius.circular(12.r), bottomRight: Radius.circular(12.r)),
//                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
//                  ),
//                  child: Row(
//                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                    children: [
//                      Column(
//                        crossAxisAlignment: CrossAxisAlignment.start,
//                        children: [
//                          Row(
//                            children: [
//                              Icon(p.icon, color: AppColors.zinc500, size: 16.sp),
//                              SizedBox(width: 8.w),
//                              Text(p.name, style: AppTypography.body(size: 14, weight: AppTypography.fontWeightBold, color: AppColors.zinc100)),
//                            ],
//                          ),
//                          SizedBox(height: 4.h),
//                          Text("ID: SENS-${100+p.id}", style: AppTypography.body2(size: 11, weight: AppTypography.fontWeightRegular, color: AppColors.zinc500)),
//                        ],
//                      ),
//                      RichText(
//                        text: TextSpan(
//                          children: [
//                            TextSpan(text: p.value, style: AppTypography.display2(size: 24, weight: AppTypography.fontWeightBold, color: AppColors.emerald400)),
//                            TextSpan(text: " ${p.unit}", style: AppTypography.body(size: 14, weight: AppTypography.fontWeightRegular, color: AppColors.zinc500)),
//                          ]
//                        ),
//                      )
//                    ],
//                  ),
//                )),

//                SizedBox(height: 24.h),
//                Align(
//                  alignment: Alignment.centerLeft,
//                  child: Text("SYSTEM LOGS", style: AppTypography.body1(size: 12, weight: AppTypography.fontWeightBold, color: AppColors.zinc500, letterSpacing: 1.5)),
//                ),
//                SizedBox(height: 12.h),
//                Container(
//                  width: double.infinity,
//                  padding: EdgeInsets.all(16.w),
//                  decoration: BoxDecoration(
//                    color: Colors.black45,
//                    border: Border.all(color: AppColors.zinc800),
//                    borderRadius: BorderRadius.circular(8.r),
//                  ),
//                  child: const Column(
//                    crossAxisAlignment: CrossAxisAlignment.start,
//                    children: [
//                      LogText(time: "14:02:11", msg: "Packet received from Gateway_01", color: AppColors.zinc400),
//                      LogText(time: "14:02:15", msg: "TSS Sensor calibration OK", color: AppColors.zinc400),
//                      LogText(time: "14:02:44", msg: "COD slight variance detected", color: AppColors.amber500),
//                      LogText(time: "14:03:01", msg: "Sync complete", color: AppColors.zinc400),
//                    ],
//                  ),
//                )
//              ],
//            ),
//         )
//       ],
//     );
//   }
// }


