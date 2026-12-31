/// Languages supported by [RephraseService].
enum AppLanguage {
  englishUS('English (US)', 'EN-US'),
  englishUK('English (UK)', 'EN-UK'),
  englishIN('English (IN)', 'EN-IN'),
  spanish('Español', 'ES'),
  french('Français', 'FR'),
  german('Deutsch', 'DE');

  const AppLanguage(this.label, this.code);

  final String label;
  final String code;
}

/// Rewrite styles supported by [RephraseService].
enum RewriteMode {
  polish,
  simpleEnglish,
  formal,
  professional,
  casual,
  creative,
  friendly,
  concise,
  detailed,
  grammar,
  spelling,
  vocabulary,
  summarize,
  expand,
  synonyms,
  natural,
}

/// Provides AI-style sentence rephrasing and Simple English rewriting.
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

  static const Map<String, String> _simpleEnglishReplacements = {
    'in order to': 'to',
    'due to the fact that': 'because',
    'at this point in time': 'now',
    'prioritized for action': 'top priority',
    'utilize': 'use',
    'implement': 'set up',
    'approximately': 'about',
    'suboptimal': 'not great',
    'obtain': 'get',
    'resolve': 'fix',
    'ensure': 'make sure',
    'significant': 'a lot of',
    'excellent': 'very good',
    'demonstrate': 'show',
    'require': 'need',
    'commence': 'start',
    'terminate': 'end',
    'assist': 'help',
    'sufficient': 'enough',
    'consequently': 'so',
    'therefore': 'so',
    'however': 'but',
    'additionally': 'also',
    'frequently': 'often',
    'immediately': 'right away',
    'currently': 'now',
    'individual': 'person',
    'purchase': 'buy',
    'review': 'check',
    'should': 'need to',
  };

  static const Map<String, String> _formalReplacements = {
    "can't": 'cannot',
    "don't": 'do not',
    "won't": 'will not',
    "i'm": 'I am',
    'cant': 'cannot',
    'dont': 'do not',
    'wont': 'will not',
    'im': 'I am',
    'gonna': 'intend to',
    'wanna': 'would like to',
    'going to': 'intend to',
    'want to': 'would like to',
    'need to': 'must',
    'should': 'ought to',
    'check': 'inspect',
    'review': 'inspect',
    'fix': 'rectify',
    'get': 'obtain',
    'buy': 'acquire',
    'help': 'assist',
    'start': 'commence',
    'end': 'conclude',
    'about': 'approximately',
    'a lot of': 'a substantial amount of',
    'make sure': 'ensure',
    'right away': 'immediately',
    'very good': 'exemplary',
    'not great': 'suboptimal',
    'but': 'however',
    'so': 'therefore',
    'also': 'furthermore',
  };

  static const Map<String, String> _professionalReplacements = {
    "can't": 'cannot',
    "don't": 'do not',
    "won't": 'will not',
    "i'm": 'I am',
    'cant': 'cannot',
    'dont': 'do not',
    'wont': 'will not',
    'im': 'I am',
    'gonna': 'planning to',
    'wanna': 'would like to',
    'need to': 'should',
    'must': 'should',
    'check': 'review',
    'inspect': 'review',
    'fix': 'address',
    'rectify': 'address',
    'get': 'acquire',
    'buy': 'procure',
    'help': 'support',
    'start': 'initiate',
    'end': 'finalize',
    'make sure': 'ensure',
    'right away': 'promptly',
    'a lot of': 'substantial',
    'very good': 'strong',
    'very bad': 'concerning',
    'thanks': 'thank you',
    'asap': 'at your earliest convenience',
  };

  static const Map<String, String> _casualReplacements = {
    'cannot': "can't",
    'do not': "don't",
    'will not': "won't",
    'i am': "I'm",
    'must': 'need to',
    'ought to': 'should',
    'inspect': 'check out',
    'review': 'check out',
    'rectify': 'fix',
    'address': 'fix',
    'obtain': 'grab',
    'acquire': 'grab',
    'purchase': 'pick up',
    'procure': 'pick up',
    'assist': 'help',
    'support': 'help',
    'commence': 'kick off',
    'initiate': 'kick off',
    'conclude': 'wrap up',
    'finalize': 'wrap up',
    'approximately': 'around',
    'substantial': 'lots of',
    'ensure': 'make sure',
    'immediately': 'soon',
    'promptly': 'soon',
    'however': 'though',
    'therefore': 'so',
    'furthermore': 'plus',
    'thank you': 'thanks',
  };

  static const Map<String, String> _creativeReplacements = {
    'check out': 'explore',
    'check': 'explore',
    'review': 'reimagine',
    'fix': 'transform',
    'make sure': 'craft',
    'help': 'empower',
    'start': 'ignite',
    'end': 'bring to life',
    'very good': 'extraordinary',
    'good': 'inspiring',
    'big': 'bold',
    'fast': 'effortless',
    'idea': 'vision',
    'plan': 'blueprint',
    'clean': 'refresh',
  };

  static const Map<String, String> _friendlyReplacements = {
    'must': 'let us',
    'should': 'let us',
    'need to': 'let us',
    'explore': 'take a look at',
    'inspect': 'take a look at',
    'review': 'take a look at',
    'check': 'take a look at',
    'fix': 'tidy up',
    'rectify': 'tidy up',
    'ensure': 'make sure',
    'assist': 'help out',
    'help': 'help out',
    'cannot': "can't",
    'do not': "don't",
    'will not': "won't",
    'suboptimal': 'a bit tricky',
    'thank you': 'thanks so much',
    'thanks': 'thanks so much',
  };

  static const Map<String, String> _conciseReplacements = {
    'let us': '',
    'take a look at': 'check',
    'in order to': 'to',
    'due to the fact that': 'because',
    'at this point in time': 'now',
    'a substantial amount of': 'much',
    'a lot of': 'many',
    'at your earliest convenience': 'soon',
    'thanks so much': 'thanks',
    'make sure': 'ensure',
    'check out': 'check',
    'tidy up': 'fix',
    'help out': 'help',
    'would like to': 'want to',
    'intend to': 'will',
    'planning to': 'will',
    'going to': 'will',
    'currently': 'now',
    'approximately': 'about',
  };

  static const Map<String, String> _detailedReplacements = {
    'check': 'thoroughly inspect and verify',
    'fix': 'identify and resolve',
    'help': 'provide guidance and support',
    'start': 'carefully initiate',
    'end': 'bring to a complete close',
    'ensure': 'take steps to ensure',
    'soon': 'as soon as practical',
    'now': 'at the current stage',
    'about': 'approximately',
    'many': 'a significant number of',
    'much': 'a substantial amount of',
    'thanks': 'thank you very much for your help',
    'plan': 'comprehensive step-by-step plan',
    'idea': 'well-structured idea',
  };

  static const Map<String, String> _grammarReplacements = {
    'cant': "can't",
    'dont': "don't",
    'wont': "won't",
    'didnt': "didn't",
    'doesnt': "doesn't",
    'isnt': "isn't",
    'arent': "aren't",
    'wasnt': "wasn't",
    'werent': "weren't",
    'havent': "haven't",
    'hasnt': "hasn't",
    'im': "I'm",
    'ive': "I've",
    'youre': "you're",
    'theyre': "they're",
    'weve': "we've",
    'i': 'I',
    'he go': 'he goes',
    'she go': 'she goes',
    'it go': 'it goes',
    'he have': 'he has',
    'she have': 'she has',
    'it have': 'it has',
    'they was': 'they were',
    'we was': 'we were',
    'you was': 'you were',
    'there is many': 'there are many',
    'there is several': 'there are several',
    'alot': 'a lot',
    'recieve': 'receive',
    'seperate': 'separate',
    'definately': 'definitely',
    'occured': 'occurred',
    'untill': 'until',
    'wierd': 'weird',
    'thier': 'their',
    'should of': 'should have',
    'could of': 'could have',
    'would of': 'would have',
  };

  static const Map<String, String> _spellingReplacements = {
    'teh': 'the',
    'adn': 'and',
    'taht': 'that',
    'wich': 'which',
    'becuase': 'because',
    'beacuse': 'because',
    'recieve': 'receive',
    'beleive': 'believe',
    'achive': 'achieve',
    'seperate': 'separate',
    'definately': 'definitely',
    'definitly': 'definitely',
    'occured': 'occurred',
    'untill': 'until',
    'wierd': 'weird',
    'thier': 'their',
    'freind': 'friend',
    'tommorow': 'tomorrow',
    'tommorrow': 'tomorrow',
    'neccessary': 'necessary',
    'necesary': 'necessary',
    'accomodate': 'accommodate',
    'enviroment': 'environment',
    'goverment': 'government',
    'calender': 'calendar',
    'maintenence': 'maintenance',
    'rainwter': 'rainwater',
    'guters': 'gutters',
  };

  static const Map<String, String> _vocabularyReplacements = {
    'good': 'exceptional',
    'bad': 'adverse',
    'big': 'substantial',
    'small': 'minimal',
    'fast': 'rapid',
    'slow': 'gradual',
    'make': 'cultivate',
    'use': 'leverage',
    'show': 'demonstrate',
    'tell': 'communicate',
    'ask': 'inquire',
    'think': 'consider',
    'know': 'recognize',
    'need': 'require',
    'want': 'desire',
    'help': 'facilitate',
    'start': 'launch',
    'stop': 'halt',
    'change': 'transform',
    'keep': 'preserve',
    'check': 'evaluate',
    'fix': 'remediate',
    'save': 'conserve',
    'collect': 'harvest',
  };

  static const Map<String, String> _naturalReplacements = {
    'it is necessary to': 'we need to',
    'it is important to': 'make sure to',
    'in order to': 'to',
    'due to the fact that': 'because',
    'at this point in time': 'right now',
    'has the ability to': 'can',
    'is able to': 'can',
    'are able to': 'can',
    'utilize': 'use',
    'obtain': 'get',
    'purchase': 'buy',
    'commence': 'start',
    'terminate': 'stop',
    'prior to': 'before',
    'subsequent to': 'after',
    'regarding': 'about',
    'numerous': 'many',
    'sufficient': 'enough',
    'cannot': "can't",
    'do not': "don't",
    'will not': "won't",
    'i am': "I'm",
    'we are': "we're",
    'it is': "it's",
  };

  static const Map<RewriteMode, Map<String, String>> _modeReplacements = {
    RewriteMode.simpleEnglish: _simpleEnglishReplacements,
    RewriteMode.formal: _formalReplacements,
    RewriteMode.professional: _professionalReplacements,
    RewriteMode.casual: _casualReplacements,
    RewriteMode.creative: _creativeReplacements,
    RewriteMode.friendly: _friendlyReplacements,
    RewriteMode.concise: _conciseReplacements,
    RewriteMode.detailed: _detailedReplacements,
    RewriteMode.grammar: _grammarReplacements,
    RewriteMode.spelling: _spellingReplacements,
    RewriteMode.vocabulary: _vocabularyReplacements,
    RewriteMode.natural: _naturalReplacements,
  };

  /// Rewrites [input] using the requested [mode] and [language].
  Future<String> rephrase(
    String input, {
    RewriteMode mode = RewriteMode.polish,
    AppLanguage language = AppLanguage.englishUS,
    int variant = 0,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));

    var cleaned = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return '';

    String result;
    if (mode == RewriteMode.summarize) {
      result = _summarizeText(cleaned, language: language);
    } else if (mode == RewriteMode.expand) {
      result = _expandSentence(cleaned);
    } else if (mode == RewriteMode.synonyms) {
      result = _replaceWithSynonyms(cleaned, variant: variant);
    } else {
      final replacements = _modeReplacements[mode];
      if (replacements != null) {
        cleaned = cleaned.replaceFirst(
          RegExp(r'^(Summary|Resumen|Résumé|Zusammenfassung):\s*', caseSensitive: false),
          '',
        );
        cleaned = _applyReplacements(cleaned, replacements)
            .replaceAll(RegExp(r'\s+([,.!?])'), r'$1')
            .replaceAll(RegExp(r'\s+'), ' ');
        result = _finalizeSentence(cleaned);
        if (variant > 0) {
          result = _replaceWithSynonyms(result, variant: variant);
        }
      } else {
        cleaned = _applyReplacements(cleaned, _polishReplacements);
        final finalized = _finalizeSentence(cleaned);

        switch (variant % 3) {
          case 1:
            result = '${_summaryPrefix(language)}: $finalized';
          case 2:
            final withoutPeriod = finalized.substring(0, finalized.length - 1);
            result = '$withoutPeriod — prioritized for action.';
          default:
            result = finalized;
        }
      }
    }

    return _applyLanguageLocalization(result, language);
  }

  static const Map<String, String> _ukSpellingReplacements = {
    'color': 'colour',
    'neighbor': 'neighbour',
    'organize': 'organise',
    'organized': 'organised',
    'center': 'centre',
    'analyze': 'analyse',
    'program': 'programme',
  };

  String _summaryPrefix(AppLanguage language) {
    switch (language) {
      case AppLanguage.spanish:
        return 'Resumen';
      case AppLanguage.french:
        return 'Résumé';
      case AppLanguage.german:
        return 'Zusammenfassung';
      case AppLanguage.englishUS:
      case AppLanguage.englishUK:
      case AppLanguage.englishIN:
        return 'Summary';
    }
  }

  String _applyLanguageLocalization(String text, AppLanguage language) {
    if (language == AppLanguage.englishUK || language == AppLanguage.englishIN) {
      return _applyReplacements(text, _ukSpellingReplacements);
    }
    return text;
  }

  String _summarizeText(String text, {AppLanguage language = AppLanguage.englishUS}) {
    var cleaned = text
        .replaceFirst(
          RegExp(r'^(Summary|Resumen|Résumé|Zusammenfassung):\s*', caseSensitive: false),
          '',
        )
        .trim();
    final sentences = cleaned
        .split(RegExp(r'[.!?]+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    var core = sentences.isEmpty ? cleaned : sentences.first;
    const fillerPatterns = [
      r'\bplease note that\b',
      r'\bit is important to note that\b',
      r'\bbasically\b',
      r'\bactually\b',
      r'\breally\b',
      r'\bjust\b',
    ];
    for (final pattern in fillerPatterns) {
      core = core.replaceAll(RegExp(pattern, caseSensitive: false), '');
    }
    core = core.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (core.isEmpty) return '';

    return '${_summaryPrefix(language)}: ${_finalizeSentence(core)}';
  }

  static const Map<String, String> _expandAbbreviations = {
    'w/': 'with',
    'info': 'information',
    'approx': 'approximately',
    'min': 'minimum',
    'max': 'maximum',
    'est': 'estimated',
  };

  String _expandSentence(String text) {
    var cleaned = text
        .replaceFirst(RegExp(r'^Summary:\s*', caseSensitive: false), '')
        .replaceAll('&', 'and')
        .trim();
    cleaned = _applyReplacements(cleaned, _expandAbbreviations)
        .replaceAll(RegExp(r'[.!?]+$'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return '';

    final wordCount = cleaned.split(' ').length;
    final hasClause = RegExp(
      r'\b(because|so that|in order to|to ensure)\b',
      caseSensitive: false,
    ).hasMatch(cleaned);

    if (wordCount <= 8 && !hasClause) {
      cleaned = '$cleaned to ensure clarity and consistent progress';
    }

    return _finalizeSentence(cleaned);
  }

  static const Map<String, List<String>> _synonymGroups = {
    'clean': ['wash', 'rinse', 'tidy'],
    'check': ['inspect', 'verify', 'examine'],
    'save': ['store', 'conserve', 'keep'],
    'collect': ['gather', 'harvest', 'capture'],
    'good': ['great', 'solid', 'reliable'],
    'big': ['large', 'wide', 'major'],
    'small': ['compact', 'minor', 'little'],
    'fast': ['quick', 'swift', 'prompt'],
    'help': ['assist', 'support', 'aid'],
    'fix': ['repair', 'mend', 'resolve'],
    'start': ['begin', 'launch', 'open'],
    'plan': ['strategy', 'schedule', 'outline'],
    'roof': ['rooftop', 'overhead', 'canopy'],
    'tank': ['reservoir', 'cistern', 'basin'],
  };

  String _replaceWithSynonyms(String text, {int variant = 0}) {
    var cleaned = text.replaceFirst(RegExp(r'^Summary:\s*', caseSensitive: false), '').trim();
    final map = {
      for (final entry in _synonymGroups.entries)
        entry.key: entry.value[variant % entry.value.length],
    };
    cleaned = _applyReplacements(cleaned, map).replaceAll(RegExp(r'\s+'), ' ');
    return _finalizeSentence(cleaned);
  }

  String _applyReplacements(String text, Map<String, String> replacements) {
    var result = text;
    for (final entry in replacements.entries) {
      result = result.replaceAll(
        RegExp(r'\b' + RegExp.escape(entry.key.trim()) + r'\b', caseSensitive: false),
        entry.value,
      );
    }
    return result;
  }

  String _finalizeSentence(String text) {
    var result = text.trim();
    if (result.isEmpty) return '';
    result = result[0].toUpperCase() + result.substring(1);
    if (!RegExp(r'[.!?]$').hasMatch(result)) {
      result = '$result.';
    }
    return result;
  }
}
