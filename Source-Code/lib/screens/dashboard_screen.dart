import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/rewrite_history_entry.dart';
import '../services/rephrase_service.dart';
import '../widgets/responsive_center.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.onCalculate,
    this.onHistory,
    this.onGuide,
    this.onToggleTheme,
    this.selectedLanguage,
    this.onLanguageChanged,
    this.autoSaveHistory = true,
    this.rewriteHistory,
    this.onRewriteRecorded,
    this.onClearRewriteHistory,
  });

  final VoidCallback onCalculate;
  final VoidCallback? onHistory;
  final VoidCallback? onGuide;
  final VoidCallback? onToggleTheme;
  final AppLanguage? selectedLanguage;
  final ValueChanged<AppLanguage>? onLanguageChanged;
  final bool autoSaveHistory;
  final List<RewriteHistoryEntry>? rewriteHistory;
  final ValueChanged<RewriteHistoryEntry>? onRewriteRecorded;
  final VoidCallback? onClearRewriteHistory;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _sentenceController = TextEditingController();
  final List<String> _savedSentences = [];
  final List<RewriteHistoryEntry> _localHistory = [];
  final RephraseService _rephraseService = const RephraseService();
  RewriteMode? _activeRewriteMode;
  bool _isRegenerating = false;
  RewriteMode _lastRewriteMode = RewriteMode.polish;
  String? _lastSourceText;
  AppLanguage _localLanguage = AppLanguage.englishUS;
  int _rephraseVariant = 0;

  AppLanguage get _language => widget.selectedLanguage ?? _localLanguage;
  List<RewriteHistoryEntry> get _history => widget.rewriteHistory ?? _localHistory;

  @override
  void dispose() {
    _sentenceController.dispose();
    super.dispose();
  }

  void _saveSentence() {
    final text = _sentenceController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _savedSentences.insert(0, text);
      _sentenceController.clear();
      _rephraseVariant = 0;
    });
  }

  Future<void> _copyText(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: trimmed));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _restoreRewrite(RewriteHistoryEntry entry) {
    setState(() {
      _sentenceController.value = TextEditingValue(
        text: entry.rewritten,
        selection: TextSelection.collapsed(offset: entry.rewritten.length),
      );
    });
  }

  void _clearRewriteHistory() {
    if (widget.onClearRewriteHistory != null) {
      widget.onClearRewriteHistory!();
    } else {
      setState(() => _localHistory.clear());
    }
  }

  Future<void> _rewriteSentence(RewriteMode mode, {bool isRegenerate = false}) async {
    final currentText = _sentenceController.text.trim();
    if (currentText.isEmpty || _activeRewriteMode != null || _isRegenerating) return;

    final sourceText = isRegenerate && (_lastSourceText?.isNotEmpty ?? false)
        ? _lastSourceText!
        : currentText;
    final nextVariant = isRegenerate ? _rephraseVariant + 1 : _rephraseVariant;

    setState(() {
      _activeRewriteMode = mode;
      _isRegenerating = isRegenerate;
    });
    final rewritten = await _rephraseService.rephrase(
      sourceText,
      mode: mode,
      language: _language,
      variant: nextVariant,
    );
    if (!mounted) return;

    final entry = RewriteHistoryEntry(
      original: sourceText,
      rewritten: rewritten,
      mode: mode,
      createdAt: DateTime.now(),
    );

    setState(() {
      _activeRewriteMode = null;
      _isRegenerating = false;
      _lastRewriteMode = mode;
      _lastSourceText = sourceText;
      if (isRegenerate || mode == RewriteMode.polish || mode == RewriteMode.synonyms) {
        _rephraseVariant = nextVariant + (isRegenerate ? 0 : 1);
      } else {
        _rephraseVariant = 0;
      }
      if (widget.autoSaveHistory && widget.onRewriteRecorded == null) {
        _localHistory.insert(0, entry);
      }
      _sentenceController.value = TextEditingValue(
        text: rewritten,
        selection: TextSelection.collapsed(offset: rewritten.length),
      );
    });
    if (widget.autoSaveHistory) {
      widget.onRewriteRecorded?.call(entry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: ResponsiveCenter(
          maxWidth: 960,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HomeHeader(
                colors: colors,
                textTheme: textTheme,
                onToggleTheme: widget.onToggleTheme,
              ),
              const SizedBox(height: 20),
              _HeroCard(
                colors: colors,
                textTheme: textTheme,
                onCalculate: widget.onCalculate,
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Quick Note', textTheme: textTheme),
              const SizedBox(height: 12),
              _SentenceInputCard(
                controller: _sentenceController,
                savedSentences: _savedSentences,
                activeRewriteMode: _isRegenerating ? null : _activeRewriteMode,
                isRegenerating: _isRegenerating,
                selectedLanguage: _language,
                onLanguageChanged: (language) {
                  if (widget.onLanguageChanged != null) {
                    widget.onLanguageChanged!(language);
                  } else {
                    setState(() => _localLanguage = language);
                  }
                },
                onRewrite: (mode) => _rewriteSentence(mode),
                onRegenerate: () => _rewriteSentence(_lastRewriteMode, isRegenerate: true),
                onCopy: () => _copyText(_sentenceController.text),
                onSave: _saveSentence,
                onClear: () => setState(() {
                  _sentenceController.clear();
                  _rephraseVariant = 0;
                  _lastSourceText = null;
                }),
                onChanged: (_) => setState(() {
                  _lastSourceText = null;
                }),
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  _SectionTitle(title: 'Rewrite History', textTheme: textTheme),
                  const Spacer(),
                  if (_history.isNotEmpty)
                    TextButton(
                      onPressed: _clearRewriteHistory,
                      child: const Text('Clear all'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              _RewriteHistorySection(
                entries: _history,
                onRestore: _restoreRewrite,
                onCopy: (entry) => _copyText(entry.rewritten),
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Overview', textTheme: textTheme),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.water_drop_rounded,
                      label: 'Harvest Potential',
                      value: '12,400 L',
                      trend: '+14% this month',
                      accentColor: colors.primary,
                      containerColor: colors.primaryContainer.withValues(alpha: 0.45),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      icon: Icons.savings_rounded,
                      label: 'Est. Savings',
                      value: '₹3,200',
                      trend: 'Optimal efficiency',
                      accentColor: colors.tertiary,
                      containerColor: colors.tertiaryContainer.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Quick Actions', textTheme: textTheme),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.calculate_rounded,
                      label: 'Calculate',
                      subtitle: 'New estimate',
                      color: colors.primary,
                      onTap: widget.onCalculate,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.history_rounded,
                      label: 'History',
                      subtitle: 'Saved plans',
                      color: colors.secondary,
                      onTap: widget.onHistory,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionCard(
                      icon: Icons.menu_book_rounded,
                      label: 'Guide',
                      subtitle: 'Best practices',
                      color: colors.tertiary,
                      onTap: widget.onGuide,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _SectionTitle(title: 'Smart Insights', textTheme: textTheme),
              const SizedBox(height: 12),
              _InsightCard(
                icon: Icons.wb_cloudy_rounded,
                title: 'Peak Rainy Window',
                description: 'Clean roof gutters and first-flush diverters before the next shower to maximize collection quality.',
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 10),
              _InsightCard(
                icon: Icons.eco_rounded,
                title: 'Storage Tip',
                description: 'Sizing your tank to 15–20% of annual roof runoff balances cost and year-round supply.',
                colors: colors,
                textTheme: textTheme,
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.colors,
    required this.textTheme,
    this.onToggleTheme,
  });

  final ColorScheme colors;
  final TextTheme textTheme;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colors.primary, colors.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smartly',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                'Intelligent rainwater & resource planner',
                style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        if (onToggleTheme != null) ...[
          IconButton.filledTonal(
            onPressed: onToggleTheme,
            icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
          ),
          const SizedBox(width: 8),
        ],
        IconButton.filledTonal(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('All systems up to date'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          icon: const Icon(Icons.notifications_none_rounded),
          tooltip: 'Notifications',
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.colors,
    required this.textTheme,
    required this.onCalculate,
  });

  final ColorScheme colors;
  final TextTheme textTheme;
  final VoidCallback onCalculate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'SMART PLANNER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Estimate your rainwater potential',
            style: textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Calculate roof runoff, optimal tank size, and annual savings in seconds.',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: onCalculate,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: colors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.calculate_rounded, size: 20),
            label: const Text(
              'Start calculation',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.textTheme});

  final String title;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.trend,
    required this.accentColor,
    required this.containerColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final String trend;
  final Color accentColor;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 20),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              trend,
              style: textTheme.labelSmall?.copyWith(color: accentColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      color: colors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SentenceInputCard extends StatelessWidget {
  const _SentenceInputCard({
    required this.controller,
    required this.savedSentences,
    required this.activeRewriteMode,
    required this.isRegenerating,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.onRewrite,
    required this.onRegenerate,
    required this.onCopy,
    required this.onSave,
    required this.onClear,
    required this.onChanged,
    required this.colors,
    required this.textTheme,
  });

  final TextEditingController controller;
  final List<String> savedSentences;
  final RewriteMode? activeRewriteMode;
  final bool isRegenerating;
  final AppLanguage selectedLanguage;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final ValueChanged<RewriteMode> onRewrite;
  final VoidCallback onRegenerate;
  final VoidCallback onCopy;
  final VoidCallback onSave;
  final VoidCallback onClear;
  final ValueChanged<String> onChanged;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final hasText = controller.text.trim().isNotEmpty;
    final isBusy = activeRewriteMode != null || isRegenerating;

    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              onChanged: onChanged,
              minLines: 3,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: 'Write a sentence or note...',
                hintStyle: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                filled: true,
                fillColor: colors.surface,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: colors.primary, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                PopupMenuButton<AppLanguage>(
                  initialValue: selectedLanguage,
                  enabled: !isBusy,
                  tooltip: 'Select language',
                  onSelected: onLanguageChanged,
                  itemBuilder: (context) => [
                    for (final lang in AppLanguage.values)
                      PopupMenuItem<AppLanguage>(
                        value: lang,
                        child: Row(
                          children: [
                            Expanded(child: Text(lang.label)),
                            if (lang == selectedLanguage)
                              Icon(Icons.check_rounded, size: 18, color: colors.primary),
                          ],
                        ),
                      ),
                  ],
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.language_rounded, size: 16, color: colors.primary),
                        const SizedBox(width: 6),
                        Text(
                          selectedLanguage.label,
                          style: textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.arrow_drop_down_rounded, size: 18, color: colors.onSurfaceVariant),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${controller.text.length} characters',
                  style: textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (hasText && !isBusy)
                  TextButton(
                    onPressed: onClear,
                    child: const Text('Clear'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  _RewriteButton(
                    label: 'Simple English',
                    loadingLabel: 'Simplifying...',
                    icon: Icons.short_text_rounded,
                    isLoading: activeRewriteMode == RewriteMode.simpleEnglish,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.simpleEnglish) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Formal',
                    loadingLabel: 'Refining...',
                    icon: Icons.work_outline_rounded,
                    isLoading: activeRewriteMode == RewriteMode.formal,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.formal) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Professional',
                    loadingLabel: 'Polishing...',
                    icon: Icons.badge_outlined,
                    isLoading: activeRewriteMode == RewriteMode.professional,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.professional) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Casual',
                    loadingLabel: 'Relaxing...',
                    icon: Icons.chat_bubble_outline_rounded,
                    isLoading: activeRewriteMode == RewriteMode.casual,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.casual) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Creative',
                    loadingLabel: 'Crafting...',
                    icon: Icons.palette_outlined,
                    isLoading: activeRewriteMode == RewriteMode.creative,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.creative) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Friendly',
                    loadingLabel: 'Warming up...',
                    icon: Icons.sentiment_satisfied_alt_rounded,
                    isLoading: activeRewriteMode == RewriteMode.friendly,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.friendly) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Concise',
                    loadingLabel: 'Shortening...',
                    icon: Icons.compress_rounded,
                    isLoading: activeRewriteMode == RewriteMode.concise,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.concise) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Detailed',
                    loadingLabel: 'Expanding...',
                    icon: Icons.notes_rounded,
                    isLoading: activeRewriteMode == RewriteMode.detailed,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.detailed) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Fix Grammar',
                    loadingLabel: 'Checking...',
                    icon: Icons.spellcheck_rounded,
                    isLoading: activeRewriteMode == RewriteMode.grammar,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.grammar) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Fix Spelling',
                    loadingLabel: 'Fixing...',
                    icon: Icons.abc_rounded,
                    isLoading: activeRewriteMode == RewriteMode.spelling,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.spelling) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Enhance Vocab',
                    loadingLabel: 'Enriching...',
                    icon: Icons.auto_stories_outlined,
                    isLoading: activeRewriteMode == RewriteMode.vocabulary,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.vocabulary) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Summarize',
                    loadingLabel: 'Summarizing...',
                    icon: Icons.summarize_outlined,
                    isLoading: activeRewriteMode == RewriteMode.summarize,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.summarize) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Expand',
                    loadingLabel: 'Elaborating...',
                    icon: Icons.unfold_more_rounded,
                    isLoading: activeRewriteMode == RewriteMode.expand,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.expand) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Synonyms',
                    loadingLabel: 'Swapping...',
                    icon: Icons.swap_horiz_rounded,
                    isLoading: activeRewriteMode == RewriteMode.synonyms,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.synonyms) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Natural',
                    loadingLabel: 'Smoothing...',
                    icon: Icons.record_voice_over_outlined,
                    isLoading: activeRewriteMode == RewriteMode.natural,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.natural) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'AI Rephrase',
                    loadingLabel: 'Rephrasing...',
                    icon: Icons.auto_awesome_rounded,
                    isLoading: !isRegenerating && activeRewriteMode == RewriteMode.polish,
                    onPressed: hasText && !isBusy ? () => onRewrite(RewriteMode.polish) : null,
                    colors: colors,
                  ),
                  _RewriteButton(
                    label: 'Regenerate',
                    loadingLabel: 'Generating...',
                    icon: Icons.refresh_rounded,
                    isLoading: isRegenerating,
                    onPressed: hasText && !isBusy ? onRegenerate : null,
                    colors: colors,
                  ),
                  OutlinedButton.icon(
                    onPressed: hasText && !isBusy ? onCopy : null,
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: hasText && !isBusy ? onSave : null,
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text('Save'),
                  ),
                ],
              ),
            ),
            if (savedSentences.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              for (final sentence in savedSentences.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          sentence,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RewriteButton extends StatelessWidget {
  const _RewriteButton({
    required this.label,
    required this.loadingLabel,
    required this.icon,
    required this.isLoading,
    required this.onPressed,
    required this.colors,
  });

  final String label;
  final String loadingLabel;
  final IconData icon;
  final bool isLoading;
  final VoidCallback? onPressed;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: isLoading
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: colors.primary,
              ),
            )
          : Icon(icon, size: 18),
      label: Text(isLoading ? loadingLabel : label),
    );
  }
}

class _RewriteHistorySection extends StatelessWidget {
  const _RewriteHistorySection({
    required this.entries,
    required this.onRestore,
    required this.onCopy,
    required this.colors,
    required this.textTheme,
  });

  final List<RewriteHistoryEntry> entries;
  final ValueChanged<RewriteHistoryEntry> onRestore;
  final ValueChanged<RewriteHistoryEntry> onCopy;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Card(
        color: colors.surfaceContainerLow,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.history_rounded, color: colors.onSurfaceVariant, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'No rewrites yet. Try any rewrite option above to save it here.',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final entry in entries.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              color: colors.surfaceContainerLow,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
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
                        const Spacer(),
                        IconButton(
                          onPressed: () => onRestore(entry),
                          icon: const Icon(Icons.replay_rounded, size: 18),
                          tooltip: 'Use in editor',
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          onPressed: () => onCopy(entry),
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          tooltip: 'Copy rewrite',
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      entry.rewritten,
                      style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From: ${entry.original}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.colors,
    required this.textTheme,
  });

  final IconData icon;
  final String title;
  final String description;
  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colors.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.secondaryContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: colors.onSecondaryContainer, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
