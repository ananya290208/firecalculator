import 'package:flutter/material.dart';
import '../models/drps_models.dart';
import '../theme/app_theme.dart';

class DrpsMiniBadge extends StatelessWidget {
  final DrpsResults results;
  final VoidCallback? onNavigateToDrps;

  const DrpsMiniBadge({
    super.key,
    required this.results,
    this.onNavigateToDrps,
  });

  @override
  Widget build(BuildContext context) {
    final tier = results.tier;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Circular Score Indicator
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: tier.bgColor,
              border: Border.all(color: tier.color.withOpacity(0.4), width: 2),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  results.totalScore.toStringAsFixed(0),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: tier.color,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Info labels
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'DESI RETIREMENT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryNavy,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: tier.bgColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: tier.color.withOpacity(0.3)),
                      ),
                      child: Text(
                        tier.title.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: tier.color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${results.totalScore.toStringAsFixed(0)} / 100 • ${tier.subtitle}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tier.color,
                  ),
                ),
              ],
            ),
          ),
          if (onNavigateToDrps != null) ...[
            const SizedBox(width: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.bgLight,
                foregroundColor: AppTheme.primaryGreen,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: AppTheme.borderLight),
                ),
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 14),
              label: const Text(
                'View Index',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
              onPressed: onNavigateToDrps,
            ),
          ],
        ],
      ),
    );
  }
}
