import '../services/rephrase_service.dart';

/// Represents a single saved sentence rewrite in history.
class RewriteHistoryEntry {
  const RewriteHistoryEntry({
    required this.original,
    required this.rewritten,
    required this.mode,
    required this.createdAt,
  });

  final String original;
  final String rewritten;
  final RewriteMode mode;
  final DateTime createdAt;

  String get modeLabel {
    switch (mode) {
      case RewriteMode.polish:
        return 'AI Rephrase';
      case RewriteMode.simpleEnglish:
        return 'Simple English';
      case RewriteMode.formal:
        return 'Formal';
      case RewriteMode.professional:
        return 'Professional';
      case RewriteMode.casual:
        return 'Casual';
      case RewriteMode.creative:
        return 'Creative';
      case RewriteMode.friendly:
        return 'Friendly';
      case RewriteMode.concise:
        return 'Concise';
      case RewriteMode.detailed:
        return 'Detailed';
      case RewriteMode.grammar:
        return 'Fix Grammar';
      case RewriteMode.spelling:
        return 'Fix Spelling';
      case RewriteMode.vocabulary:
        return 'Enhance Vocab';
      case RewriteMode.summarize:
        return 'Summarize';
      case RewriteMode.expand:
        return 'Expand';
      case RewriteMode.synonyms:
        return 'Synonyms';
      case RewriteMode.natural:
        return 'Natural';
    }
  }
}
