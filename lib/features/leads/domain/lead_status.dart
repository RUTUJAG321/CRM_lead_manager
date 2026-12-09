import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

enum LeadStatus {
  newLead('New', AppColors.statusNew),
  interested('Interested', AppColors.statusInterested),
  converted('Converted', AppColors.statusConverted),
  lost('Lost', AppColors.statusLost);

  const LeadStatus(this.label, this.color);
  final String label;
  final Color color;
}