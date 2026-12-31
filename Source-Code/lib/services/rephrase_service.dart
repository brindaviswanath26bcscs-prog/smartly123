/// Provides AI-style sentence rephrasing for the Quick Note input.
class RephraseService {
  const RephraseService();

  static const Map<String, String> _polishReplacements = {
    'cant': "can't",
    'dont': "don't",
    'wont': "won't",
    'im': "I'm",
    'i ': 'I ',
    'gonna': 'going to',
    'wanna': 'want to',
    'need to': 'should',
    'very good': 'excellent',
    'very bad': 'suboptimal',
    'a lot of': 'significant',
    'fix ': 'resolve ',
    'check ': 'review ',
    'get ': 'obtain ',
    'make sure': 'ensure',
  };

  /// Rephrases [input] into a clearer, more polished sentence.
  Future<String> rephrase(String input, {int variant = 0}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    var cleaned = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return '';

    for (final entry in _polishReplacements.entries) {
      cleaned = cleaned.replaceAll(
        RegExp(RegExp.escape(entry.key), caseSensitive: false),
        entry.value,
      );
    }

    cleaned = cleaned[0].toUpperCase() + cleaned.substring(1);
    if (!RegExp(r'[.!?]$').hasMatch(cleaned)) {
      cleaned = '$cleaned.';
    }

    switch (variant % 3) {
      case 1:
        return 'Summary: $cleaned';
      case 2:
        final withoutPeriod = cleaned.substring(0, cleaned.length - 1);
        return '$withoutPeriod — prioritized for action.';
      default:
        return cleaned;
    }
  }
}
