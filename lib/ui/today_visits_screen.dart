import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/shop_visit.dart';
import '../state/visits_controller.dart';
import 'log_visit_screen.dart';
import 'ui_tokens.dart';

class TodayVisitsScreen extends StatefulWidget {
  const TodayVisitsScreen({
    super.key,
    required this.controller,
    required this.onOfflineChanged,
    required this.offline,
  });

  final VisitsController controller;
  final ValueChanged<bool> onOfflineChanged;
  final bool offline;

  @override
  State<TodayVisitsScreen> createState() => _TodayVisitsScreenState();
}

class _TodayVisitsScreenState extends State<TodayVisitsScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_refresh);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.controller.load(),
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_refresh);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final today = widget.controller.visits
        .where((visit) => DateUtils.isSameDay(visit.visitedAt, now))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/logo.png',
                width: 44,
                height: 44,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 44,
                  height: 44,
                  color: theme.colorScheme.primaryContainer,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.storefront_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'FieldLog',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'VISIT TRACKER',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton.filledTonal(
            tooltip: widget.controller.busy ? 'Syncing visits' : 'Sync Now',
            onPressed: widget.controller.busy
                ? null
                : widget.controller.syncAll,
            icon: widget.controller.busy
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.sync_rounded),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 112),
        children: [
          _offlineBanner(context),
          const SizedBox(height: 24),
          if (today.isEmpty)
            _emptyState(context)
          else ...[
            Text('Today\'s visits', style: theme.textTheme.headlineMedium),
            const SizedBox(height: 5),
            Text(
              DateFormatters.longDate(now),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            for (final visit in today) ...[
              _visitCard(context, visit, now),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: FloatingActionButton.extended(
          onPressed: _openLogVisit,
          icon: const Icon(Icons.add),
          label: const Text('Log Visit'),
        ),
      ),
    );
  }

  Widget _offlineBanner(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = widget.offline
        ? const Color(0xFF9A6400)
        : const Color(0xFF315F92);
    final background = widget.offline
        ? const Color(0xFFFFF4D9)
        : const Color(0xFFEAF2FC);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(UiTokens.radius),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Icon(
            widget.offline ? Icons.cloud_off : Icons.cloud_done,
            color: accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Offline test mode',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: const Color(0xFF172A42),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.offline
                      ? 'ON — Sync Now and Retry will fail. Visits stay saved.'
                      : 'OFF — Sync Now and Retry can sync visits.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Tooltip(
            message: widget.offline
                ? 'Turn off simulated sync failures'
                : 'Turn on simulated sync failures',
            child: Switch(
              value: widget.offline,
              onChanged: widget.onOfflineChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) => SectionCard(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
    child: Column(
      children: [
        SizedBox(
          height: 174,
          child: Image.asset(
            'assets/shop.png',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.storefront_outlined,
              size: 88,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'A fresh day in the field',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          'Your visits will appear here. Log your first shop to get started.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: _openLogVisit,
          icon: const Icon(Icons.add),
          label: const Text('Log your first visit'),
        ),
      ],
    ),
  );

  Widget _visitCard(BuildContext context, ShopVisit visit, DateTime now) {
    final theme = Theme.of(context);
    final canRetry = visit.syncStatus == SyncStatus.failed;
    return SectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.storefront_outlined,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(visit.shopName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        OutcomeBadge(outcome: visit.outcome),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            relativeVisitTime(visit.visitedAt, now),
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: visit.syncStatus),
            ],
          ),
          if (visit.note?.isNotEmpty == true) ...[
            const SizedBox(height: 12),
            Text(
              visit.note!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (visit.photoPath != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(visit.photoPath!),
                width: double.infinity,
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 80,
                  alignment: Alignment.center,
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: const Text('Photo unavailable'),
                ),
              ),
            ),
          ],
          if (canRetry) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: widget.controller.busy
                    ? null
                    : () => widget.controller.retry(visit.id),
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Retry'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _openLogVisit() async {
    final result =
        await Navigator.push<(String, VisitOutcome, String, String?)>(
          context,
          MaterialPageRoute(builder: (_) => const LogVisitScreen()),
        );
    if (result != null) {
      await widget.controller.saveLocalFirst(
        shopName: result.$1,
        outcome: result.$2,
        note: result.$3,
        photoPath: result.$4,
      );
    }
  }
}

abstract final class DateFormatters {
  static String longDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}
