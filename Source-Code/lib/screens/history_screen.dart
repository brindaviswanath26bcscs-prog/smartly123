import 'package:material_ui/material_ui.dart';

import '../models/rewrite_history_entry.dart';
import '../widgets/responsive_center.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({
    super.key,
    this.rewriteHistory = const [],
    this.onClearHistory,
  });

  final List<RewriteHistoryEntry> rewriteHistory;
  final VoidCallback? onClearHistory;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          if (rewriteHistory.isNotEmpty && onClearHistory != null)
            TextButton(
              onPressed: onClearHistory,
              child: const Text('Clear'),
            ),
        ],
      ),
      body: rewriteHistory.isEmpty
          ? ResponsiveCenter(
              maxWidth: 640,
              child: Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.history_rounded, size: 40, color: colors.primary),
                        const SizedBox(height: 12),
                        Text(
                          'No saved rewrites yet',
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Your sentence rewrites from the Home screen will appear here automatically.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: ResponsiveCenter(
                maxWidth: 780,
                child: Column(
                  children: [
                    for (final entry in rewriteHistory)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          color: colors.surfaceContainerLow,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer.withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    entry.modeLabel,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colors.onPrimaryContainer,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  entry.rewritten,
                                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Original: ${entry.original}',
                                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
