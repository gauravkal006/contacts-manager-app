import 'package:material_ui/material_ui.dart';

import '../../domain/entities/sync_status.dart';

/// Compact indicator showing whether a contact is synced, pending, or failed.
class SyncStatusBadge extends StatelessWidget {
  const SyncStatusBadge({
    super.key,
    required this.status,
  });

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (icon, label, color) = switch (status) {
      SyncStatus.synced => (
          Icons.cloud_done_outlined,
          'Synced',
          colorScheme.primary,
        ),
      SyncStatus.pending => (
          Icons.schedule,
          'Pending',
          colorScheme.tertiary,
        ),
      SyncStatus.failed => (
          Icons.error_outline,
          'Failed',
          colorScheme.error,
        ),
    };

    return Tooltip(
      message: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
