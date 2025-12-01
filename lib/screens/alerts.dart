import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../theme/app_colors.dart';
import '../data-service/api_service.dart';
import '../models/alerts/site_alerts_model.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import '../bloc/auth/auth_event.dart';
import '../models/auth/user_data.dart';
import '../data-service/exceptions/unauthorized_exception.dart';
import '../theme/typography.dart';

// UI Models for display (compatible with existing card widgets)
class ExceedanceAlertUI {
  final String stationName;
  final String parameterName;
  final double exceedanceValue;
  final String unit;
  final String exceedanceTime;
  final bool mailDelivered;

  ExceedanceAlertUI({
    required this.stationName,
    required this.parameterName,
    required this.exceedanceValue,
    required this.unit,
    required this.exceedanceTime,
    required this.mailDelivered,
  });
}

class DeviceOfflineAlertUI {
  final String stationName;
  final String deviceName;
  final String lastPing;
  final int minutesSinceLastPing;

  DeviceOfflineAlertUI({
    required this.stationName,
    required this.deviceName,
    required this.lastPing,
    required this.minutesSinceLastPing,
  });
}

// Helper function to convert API model to UI model
ExceedanceAlertUI _convertExceedanceAlert(ExceedanceAlert apiAlert) {
  // Extract unit from parameter name if possible, or use default
  String unit = 'mg/L'; // Default unit, you may want to extract from parameter name
  return ExceedanceAlertUI(
    stationName: apiAlert.stationName,
    parameterName: apiAlert.parameterName,
    exceedanceValue: apiAlert.exceedanceValue,
    unit: unit,
    exceedanceTime: apiAlert.exceedanceTime.toIso8601String(),
    mailDelivered: apiAlert.mailDelivered,
  );
}

DeviceOfflineAlertUI _convertDeviceOfflineAlert(DeviceOfflineAlert apiAlert) {
  return DeviceOfflineAlertUI(
    stationName: apiAlert.stationName,
    deviceName: apiAlert.deviceName,
    lastPing: apiAlert.lastPing.toIso8601String(),
    minutesSinceLastPing: apiAlert.minutesSinceLastPing,
  );
}

// --- ALERTS SCREEN ---
class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _activeTab = 'process'; // 'process' or 'system'
  bool _isLoading = true;
  List<ExceedanceAlertUI> exceedanceData = [];
  List<DeviceOfflineAlertUI> offlineData = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAlerts();
  }

  Future<void> _fetchAlerts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authState = context.read<AuthBloc>().state;
      UserData? userData;
      if (authState is AuthAuthenticated) {
        userData = authState.userData;
      } else if (authState is AuthBiometricVerified) {
        userData = authState.userData;
      }

      if (userData == null) {
        throw Exception('User not authenticated');
      }

      final accessToken = userData.accessToken;
      final siteId = userData.siteId;

      print('DEBUG: AlertsScreen - Fetching alerts for site ID: $siteId');
      final response = await ApiService.getSiteAlerts(accessToken, siteId);
      
      final siteAlerts = SiteAlertsModel.fromJson(response);
      
      setState(() {
        exceedanceData = siteAlerts.exceedanceAlerts
            .map((alert) => _convertExceedanceAlert(alert))
            .toList();
        offlineData = siteAlerts.deviceOffline
            .map((alert) => _convertDeviceOfflineAlert(alert))
            .toList();
        _isLoading = false;
      });
    } on UnauthorizedException catch (e) {
      print('DEBUG: AlertsScreen - Unauthorized: ${e.message}');
      if (mounted) {
        context.read<AuthBloc>().add(const AuthLogoutRequested());
        setState(() {
          _errorMessage = 'Session expired. Please login again.';
          _isLoading = false;
        });
      }
    } catch (e) {
      print('DEBUG: AlertsScreen - Error fetching alerts: $e');
      setState(() {
        _errorMessage = 'Failed to load alerts: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.zinc950,
      appBar: AppBar(
        backgroundColor: AppColors.zinc950,
        elevation: 0,
        toolbarHeight: 70,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: AppColors.zinc400),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "ENWISE",
              style: AppTypography.overline(
                size: 10,
                weight: AppTypography.fontWeightBold,
                color: AppColors.emerald500,
                letterSpacing: 2,
              ),
            ),
            const Text(
              "Alerts",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(LucideIcons.bell, color: AppColors.zinc400),
                Positioned(
                  top: 0,
                  right: -1,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.rose500,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.zinc950, width: 2),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
      body: Column(
        children: [
          // --- Tab Toggle ---
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.zinc900,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.zinc800),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabBtn(
                      'Exceedance', 
                      'process', 
                      exceedanceData.length, 
                      LucideIcons.activity,
                      AppColors.amber500
                    )
                  ),
                  Expanded(
                    child: _buildTabBtn(
                      'Device Status', 
                      'system', 
                      offlineData.length, 
                      LucideIcons.server,
                      AppColors.rose500
                    )
                  ),
                ],
              ),
            ),
          ),

          // --- List Content ---
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.alertCircle,
                              color: AppColors.rose500,
                              size: 48,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: AppColors.zinc400,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _fetchAlerts,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.emerald500,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : _activeTab == 'process'
                        ? exceedanceData.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      LucideIcons.checkCircle,
                                      color: AppColors.emerald500,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No exceedance alerts',
                                      style: TextStyle(
                                        color: AppColors.zinc400,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                itemCount: exceedanceData.length,
                                itemBuilder: (context, index) =>
                                    ExceedanceCard(alert: exceedanceData[index]),
                              )
                        : offlineData.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      LucideIcons.checkCircle,
                                      color: AppColors.emerald500,
                                      size: 48,
                                    ),
                                    const SizedBox(height: 16),
                                    const Text(
                                      'No offline devices',
                                      style: TextStyle(
                                        color: AppColors.zinc400,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                itemCount: offlineData.length,
                                itemBuilder: (context, index) =>
                                    DeviceCard(alert: offlineData[index]),
                              ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBtn(String label, String id, int count, IconData icon, Color badgeColor) {
    final bool isActive = _activeTab == id;
    
    return GestureDetector(
      onTap: () => setState(() => _activeTab = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AppColors.zinc800 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: isActive ? Colors.white : AppColors.zinc500),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : AppColors.zinc500,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            if (count > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "$count",
                  style: const TextStyle(
                    color: AppColors.zinc950,
                    fontSize: 10,
                    fontWeight: FontWeight.bold
                  ),
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}

// --- EXCEEDANCE CARD WIDGET ---
class ExceedanceCard extends StatelessWidget {
  final ExceedanceAlertUI alert;

  const ExceedanceCard({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final DateTime dt = DateTime.parse(alert.exceedanceTime);
    final String time = DateFormat('HH:mm').format(dt);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.zinc800),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Left Warning Stripe
          Positioned(
            left: 0, top: 0, bottom: 0,
            child: Container(width: 4, color: AppColors.amber500),
          ),
          
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.stationName.toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.zinc500,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alert.parameterName,
                          style: const TextStyle(
                            color: AppColors.zinc100,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      time,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: AppColors.zinc500,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),

                // Content Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Value Box
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.amber500.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.amber500.withOpacity(0.2)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            "${alert.exceedanceValue}",
                            style: const TextStyle(
                              color: AppColors.amber500,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            alert.unit,
                            style: TextStyle(
                              color: AppColors.amber500.withOpacity(0.7),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Status
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          "Alert Status",
                          style: TextStyle(color: AppColors.zinc500, fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              alert.mailDelivered ? LucideIcons.checkCircle : LucideIcons.alertCircle,
                              size: 14,
                              color: alert.mailDelivered ? AppColors.emerald500 : AppColors.rose500,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              alert.mailDelivered ? "Mail Sent" : "Failed",
                              style: TextStyle(
                                color: alert.mailDelivered ? AppColors.emerald500 : AppColors.rose500,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            )
                          ],
                        )
                      ],
                    )
                  ],
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class DeviceCard extends StatelessWidget {
  final DeviceOfflineAlertUI alert;

  const DeviceCard({super.key, required this.alert});

  @override
  Widget build(BuildContext context) {
    final DateTime dt = DateTime.parse(alert.lastPing);
    final String time = DateFormat('HH:mm:ss').format(dt);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.zinc900,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.zinc800),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.rose500.withOpacity(0.05),
              border: const Border(bottom: BorderSide(color: AppColors.zinc800)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // --- LEFT SIDE (Icon + Text) ---
                // We wrap this in Expanded so it takes up available space but stops before the badge
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.rose500.withOpacity(0.2),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.rose500.withOpacity(0.3)),
                        ),
                        child: const Icon(LucideIcons.wifiOff, color: AppColors.rose500, size: 16),
                      ),
                      const SizedBox(width: 12),
                      
                      // Text Column
                      // We wrap this in Expanded so it fills the gap between Icon and Badge
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert.deviceName,
                              style: const TextStyle(
                                color: AppColors.zinc100,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,                    // Limit to 1 line
                              overflow: TextOverflow.ellipsis, // Add "..." if too long
                            ),
                            Text(
                              alert.stationName,
                              style: const TextStyle(
                                color: AppColors.zinc500,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(width: 8), // Safety gap

                // --- RIGHT SIDE (Badge) ---
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.rose500.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppColors.rose500.withOpacity(0.2)),
                  ),
                  child: const Text(
                    "OFFLINE",
                    style: TextStyle(
                      color: AppColors.rose500,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              ],
            ),
          ),

          // Content (Downtime & Ping)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Downtime", style: TextStyle(color: AppColors.zinc500, fontSize: 11)),
                    const SizedBox(height: 4),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "${alert.minutesSinceLastPing}",
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const TextSpan(
                            text: " mins",
                            style: TextStyle(color: AppColors.zinc500, fontSize: 12),
                          ),
                        ]
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("Last Ping", style: TextStyle(color: AppColors.zinc500, fontSize: 11)),
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: AppColors.zinc400,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
// // --- DEVICE OFFLINE CARD WIDGET ---
// class DeviceCard extends StatelessWidget {
//   final DeviceOfflineAlertUI alert;

//   const DeviceCard({super.key, required this.alert});

//   @override
//   Widget build(BuildContext context) {
//     final DateTime dt = DateTime.parse(alert.lastPing);
//     final String time = DateFormat('HH:mm:ss').format(dt);

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: AppColors.zinc900,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.zinc800),
//         boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2))],
//       ),
//       clipBehavior: Clip.antiAlias,
//       child: Column(
//         children: [
//           // Header
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: AppColors.rose500.withOpacity(0.05),
//               border: const Border(bottom: BorderSide(color: AppColors.zinc800)),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(8),
//                       decoration: BoxDecoration(
//                         color: AppColors.rose500.withOpacity(0.2),
//                         shape: BoxShape.circle,
//                         border: Border.all(color: AppColors.rose500.withOpacity(0.3)),
//                       ),
//                       child: const Icon(LucideIcons.wifiOff, color: AppColors.rose500, size: 16),
//                     ),
//                     const SizedBox(width: 12),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           alert.deviceName,
//                           style: const TextStyle(
//                             color: AppColors.zinc100,
//                             fontSize: 14,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Text(
//                           alert.stationName,
//                           style: const TextStyle(
//                             color: AppColors.zinc500,
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 0.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: AppColors.rose500.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(4),
//                     border: Border.all(color: AppColors.rose500.withOpacity(0.2)),
//                   ),
//                   child: const Text(
//                     "OFFLINE",
//                     style: TextStyle(
//                       color: AppColors.rose500,
//                       fontSize: 10,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 )
//               ],
//             ),
//           ),

//           // Content
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text("Downtime", style: TextStyle(color: AppColors.zinc500, fontSize: 11)),
//                     const SizedBox(height: 4),
//                     RichText(
//                       text: TextSpan(
//                         children: [
//                           TextSpan(
//                             text: "${alert.minutesSinceLastPing}",
//                             style: const TextStyle(
//                               fontFamily: 'monospace',
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           const TextSpan(
//                             text: " mins",
//                             style: TextStyle(color: AppColors.zinc500, fontSize: 12),
//                           ),
//                         ]
//                       ),
//                     ),
//                   ],
//                 ),
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   children: [
//                     const Text("Last Ping", style: TextStyle(color: AppColors.zinc500, fontSize: 11)),
//                     const SizedBox(height: 4),
//                     Text(
//                       time,
//                       style: const TextStyle(
//                         fontFamily: 'monospace',
//                         color: AppColors.zinc400,
//                         fontSize: 12,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }