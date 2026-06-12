import 'package:flutter/material.dart';

import '../../../core/helpers/date_helper.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../models/vaccination.dart';

/// Single vaccination entry with upcoming highlight.
class VaccinationTile extends StatelessWidget {
  const VaccinationTile({super.key, required this.vaccination});

  final Vaccination vaccination;

  @override
  Widget build(BuildContext context) {
    final isUpcoming = vaccination.isUpcoming();
    final isOverdue = vaccination.isOverdue;

    Color accent = AppTheme.primaryGreen;
    String badge = 'Scheduled';
    if (isOverdue) {
      accent = AppTheme.errorRed;
      badge = 'Overdue';
    } else if (isUpcoming) {
      accent = AppTheme.warningAmber;
      badge = 'Due Soon';
    }

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 72,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        vaccination.vaccineName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badge,
                        style: TextStyle(
                          color: accent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (vaccination.animalName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    vaccination.animalName!,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Last: ${DateHelper.formatDate(vaccination.administeredDate)}',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
                Text(
                  'Next: ${DateHelper.formatDate(vaccination.nextDueDate)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
