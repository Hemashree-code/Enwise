import 'package:flutter/material.dart';

// --- DATA MODELS ---
class Parameter {
  final int id;
  final String name;
  final String value;
  final String unit;
  final String status; // 'normal' or 'warning'
  final IconData icon;
  final String trend;
  final Color color;
  final double? avg15m; // 15 minute average value
  final String? avg15mTime; // 15 minute average timestamp
  final String? category; // e.g., "Ambient", "Water", etc.
  final bool isEditable; // Whether parameter can be edited
  final List<double>? chartData; // Chart data points for trend graph
  final int? stationParamId; // Station parameter ID for matching with latest values
  final double? latestValue; // Latest value from latest-station-parameters API
  final String? station; // Station name

  Parameter({
    required this.id,
    required this.name,
    required this.value,
    required this.unit,
    required this.status,
    required this.icon,
    required this.trend,
    required this.color,
    this.avg15m,
    this.avg15mTime,
    this.category,
    this.isEditable = false,
    this.chartData,
    this.stationParamId,
    this.latestValue,
    this.station,
  });
}


