import 'package:flutter/material.dart';
import '../models/file_model.dart';
import '../utils/app_theme.dart';
import '../utils/helpers.dart';

class VersionTile extends StatelessWidget {
  final VersionModel version;
  final bool isLatest;

  const VersionTile({
    super.key,
    required this.version,
    this.isLatest = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isLatest
            ? AppTheme.primaryColor.withOpacity(0.1)
            : AppTheme.surfaceBg.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLatest
              ? AppTheme.primaryColor.withOpacity(0.3)
              : Colors.transparent,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Version Badge
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: isLatest ? AppTheme.primaryGradient : null,
              color: isLatest ? null : AppTheme.cardBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Center(
              child: Text(
                'v${version.versionNumber}',
                style: TextStyle(
                  color: isLatest ? Colors.white : AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Version Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        version.changeDescription,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isLatest)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.successColor.withOpacity(0.15),
                          borderRadius: AppTheme.chipRadius,
                        ),
                        child: const Text(
                          'Latest',
                          style: TextStyle(
                            color: AppTheme.successColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  Helpers.formatDateTime(version.timestamp),
                  style: const TextStyle(
                    color: AppTheme.textHint,
                    fontSize: 11,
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
