import 'package:material_ui/material_ui.dart';

import '../models/shop_visit.dart';

abstract final class UiTokens {
  static const radius = 16.0;

  static Color outcomeColor(VisitOutcome outcome) => switch (outcome) {
    VisitOutcome.sale => const Color(0xFF217346),
    VisitOutcome.followUp => const Color(0xFF1E5AA8),
    VisitOutcome.noAnswer => const Color(0xFF9A6400),
    VisitOutcome.notInterested => const Color(0xFFB42318),
  };

  static Color statusColor(BuildContext context, SyncStatus status) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      SyncStatus.pending => const Color(0xFF9A6400),
      SyncStatus.syncing => scheme.primary,
      SyncStatus.synced => const Color(0xFF23804B),
      SyncStatus.failed => scheme.error,
    };
  }

  static Color statusSurface(BuildContext context, SyncStatus status) =>
      statusColor(context, status).withValues(alpha: 0.10);
}

class OutcomeBadge extends StatelessWidget {
  const OutcomeBadge({super.key, required this.outcome});

  final VisitOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final color = UiTokens.outcomeColor(outcome);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.11),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        outcome.label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final SyncStatus status;

  @override
  Widget build(BuildContext context) {
    final color = UiTokens.statusColor(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: UiTokens.statusSurface(context, status),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.name,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: padding, child: child),
  );
}

extension VisitOutcomeLabel on VisitOutcome {
  String get label => switch (this) {
    VisitOutcome.sale => 'Sale',
    VisitOutcome.followUp => 'Follow up',
    VisitOutcome.noAnswer => 'No answer',
    VisitOutcome.notInterested => 'Not interested',
  };
}

String relativeVisitTime(DateTime visitedAt, DateTime now) {
  final difference = now.difference(visitedAt);
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inHours < 1) {
    final minutes = difference.inMinutes;
    return '$minutes min${minutes == 1 ? '' : 's'} ago';
  }
  if (difference.inHours < 24 && DateUtils.isSameDay(visitedAt, now)) {
    final hours = difference.inHours;
    return '$hours hr${hours == 1 ? '' : 's'} ago';
  }
  if (DateUtils.isSameDay(visitedAt, now)) return 'Today';
  if (DateUtils.isSameDay(visitedAt, now.subtract(const Duration(days: 1)))) {
    return 'Yesterday';
  }
  return '${visitedAt.day}/${visitedAt.month}/${visitedAt.year}';
}
