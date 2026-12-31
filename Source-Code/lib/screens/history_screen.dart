import 'package:material_ui/material_ui.dart';

import '../models/rewrite_history_entry.dart';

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
          ? const Center(child: Text('No saved rewrites yet'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: rewriteHistory.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final entry = rewriteHistory[index];
                return Card(
                  color: colors.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.modeLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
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
                );
              },
            ),
    );
  }
}
