import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/claim_status.dart';

/// Icon-in-rounded-box, colored by claim status (used at the left of list/card rows).
class StatusIconBox extends StatelessWidget {
  const StatusIconBox({super.key, required this.status, this.size = 22, this.padding = 12});

  final String? status;
  final double size;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final info = claimStatusInfo(context, status);
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [info.color.withValues(alpha: 0.15), info.color.withValues(alpha: 0.08)],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(info.icon, color: info.color, size: size),
    );
  }
}

/// Small colored pill with the status label.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.dense = false});

  final String? status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final info = claimStatusInfo(context, status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: dense ? 8 : 10, vertical: dense ? 3 : 5),
      decoration: BoxDecoration(
        color: info.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(dense ? 6 : 8),
      ),
      child: Text(
        info.label,
        style: TextStyle(
          fontSize: dense ? 10 : 11,
          fontWeight: FontWeight.w700,
          color: info.color,
        ),
      ),
    );
  }
}

/// Small colored pill with the priority label.
class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});

  final String? priority;

  @override
  Widget build(BuildContext context) {
    final info = claimPriorityInfo(context, priority);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: info.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(info.icon, size: 12, color: info.color),
          const SizedBox(width: 4),
          Text(
            info.label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: info.color),
          ),
        ],
      ),
    );
  }
}

/// Category pill (folder icon + label), used on claim cards.
class CategoryChip extends StatelessWidget {
  const CategoryChip({super.key, required this.category});

  final String? category;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.lightBlue.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.folder_outlined, size: 12, color: AppColors.accent),
          const SizedBox(width: 4),
          Text(
            claimCategoryLabel(context, category),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.accent),
          ),
        ],
      ),
    );
  }
}
