import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../theme/app_colors.dart';
import '../widgets/app_header.dart';

class SiteDetailsShimmer extends StatelessWidget {
  const SiteDetailsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.zinc800,
      highlightColor: AppColors.zinc700,
      period: const Duration(milliseconds: 1500),
      child: ListView(
        padding: EdgeInsets.only(bottom: 100.h),
        children: [
          const AppHeader(title: "Dashboard"),
          
          // Site Name Banner Shimmer
          Padding(
            padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 16.h),
            child: Container(
              width: double.infinity,
              height: 28.h,
              decoration: BoxDecoration(
                color: AppColors.zinc900,
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          ),
          
          // Info Chips Shimmer
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Wrap(
              spacing: 12.w,
              runSpacing: 12.h,
              children: List.generate(4, (index) => Container(
                width: 120.w,
                height: 32.h,
                decoration: BoxDecoration(
                  color: AppColors.zinc900,
                  borderRadius: BorderRadius.circular(20.r),
                ),
              )),
            ),
          ),
          
          SizedBox(height: 32.h),
          
          // Metric Cards Shimmer (2x2 grid)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16.w,
              mainAxisSpacing: 16.h,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.3,
              children: List.generate(4, (index) => Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: AppColors.zinc900,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: AppColors.zinc800),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Title shimmer
                    Container(
                      width: 80.w,
                      height: 12.h,
                      decoration: BoxDecoration(
                        color: AppColors.zinc800,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    // Value shimmer
                    Container(
                      width: 60.w,
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: AppColors.zinc800,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                    // Subtitle shimmer
                    Container(
                      width: 100.w,
                      height: 10.h,
                      decoration: BoxDecoration(
                        color: AppColors.zinc800,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              )),
            ),
          ),
          
          SizedBox(height: 32.h),
          
          // Device Status Summary Card Shimmer
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: AppColors.zinc900,
                border: Border.all(color: AppColors.zinc800),
                borderRadius: BorderRadius.circular(24.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title shimmer
                  Container(
                    width: 180.w,
                    height: 20.h,
                    decoration: BoxDecoration(
                      color: AppColors.zinc800,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Divider
                  Container(
                    width: double.infinity,
                    height: 1.h,
                    color: AppColors.zinc800,
                  ),
                  SizedBox(height: 24.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Large number shimmer
                      Container(
                        width: 80.w,
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: AppColors.zinc800,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                      // Status rows shimmer
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: List.generate(3, (index) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: Row(
                            children: [
                              Container(
                                width: 8.w,
                                height: 8.h,
                                decoration: BoxDecoration(
                                  color: AppColors.zinc800,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Container(
                                width: 80.w,
                                height: 14.h,
                                decoration: BoxDecoration(
                                  color: AppColors.zinc800,
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}




