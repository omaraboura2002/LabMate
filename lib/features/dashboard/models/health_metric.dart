import 'package:flutter/material.dart';

class HealthMetric {
  final String label;
  final String value;

  const HealthMetric({
    required this.label,
    required this.value,
  });
}

class StatusSummary {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const StatusSummary({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
