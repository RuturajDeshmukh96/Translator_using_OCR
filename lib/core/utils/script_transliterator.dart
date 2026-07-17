class ScriptTransliterator {
  /// Maps Sinhala characters to their closest Devanagari (Hindi) equivalents.
  static const Map<String, String> _sinhalaToDevanagari = {
    // Vowels (Independent)
    'අ': 'अ', 'ආ': 'आ', 'ඇ': 'अ', 'ඈ': 'आ', 
    'ඉ': 'इ', 'ඊ': 'ई', 'උ': 'उ', 'ඌ': 'ऊ',
    'එ': 'ए', 'ඒ': 'ए', 'ඔ': 'ओ', 'ඕ': 'ओ',
    'ඓ': 'ऐ', 'ඖ': 'औ',

    // Consonants
    'ක': 'क', 'ඛ': 'ख', 'ග': 'ग', 'ඝ': 'घ', 'ඞ': 'ङ',
    'ච': 'च', 'ඡ': 'छ', 'ජ': 'ज', 'ඣ': 'झ', 'ඤ': 'ञ',
    'ට': 'ट', 'ඨ': 'ठ', 'ඩ': 'ड', 'ඪ': 'ढ', 'ණ': 'ण',
    'ත': 'त', 'ථ': 'थ', 'ද': 'द', 'ධ': 'ध', 'න': 'न',
    'ප': 'प', 'ඵ': 'फ', 'බ': 'ब', 'භ': 'भ', 'ම': 'म',
    'ය': 'य', 'ර': 'र', 'ල': 'ल', 'ව': 'व', 
    'ශ': 'श', 'ෂ': 'ष', 'ස': 'स', 'හ': 'ह', 'ළ': 'ल',

    // Vowel Signs (Attached to consonants)
    'ා': 'ा', 'ැ': 'ा', 'ෑ': 'ा',
    'ි': 'ि', 'ී': 'ी', 'ු': 'ु', 'ූ': 'ू',
    'ෙ': 'े', 'ේ': 'े', 'ෛ': 'ै',
    'ො': 'ो', 'ෝ': 'ो', 'ෞ': 'ौ',
    'ෘ': 'ृ',

    // Misc
    'ං': 'ं', 'ඃ': 'ः', '්': '्',
  };

  /// Maps common Sinhala words to their semantic Hindi equivalents to fix "sound vs meaning" issue.
  static const Map<String, String> _semanticMap = {
    // Pronouns
    'මම': 'मैं', 'ඔයා': 'तुम', 'ඔබ': 'आप', 'අපි': 'हम',
    'මගේ': 'मेरा', 'ඔයාගේ': 'तुम्हारा', 'අපේ': 'हमारा',
    
    // Common Nouns/Objects
    'ගෙදර': 'घर', 'කෑම': 'खाना', 'වතුර': 'पानी', 'පොත': 'किताब',
    'ලංකාව': 'श्रीलंका', 'පාසල': 'स्कूल', 'වැඩ': 'काम',
    
    // Verbs/Actions
    'යනවා': 'जाना', 'ආවා': 'आया', 'ඉන්නවා': 'हूँ',
    'කරනවා': 'करना', 'බලනවා': 'देखना', 'දෙනවා': 'देना',
    
    // Adjectives/Adverbs
    'හොඳ': 'अच्छा', 'නරක': 'बुरा', 'ලස්සන': 'सुंदर',
    'ඉක්මනින්': 'जल्दी', 'දැන්': 'अब', 'පස්සේ': 'बाद में',
    
    // Phrases/Small talk
    'ස්තූතියි': 'धन्यवाद', 'ආයුබෝවන්': 'नमस्ते',
    'ඔව්': 'हाँ', 'නෑ': 'नहीं', 'නැහැ': 'नहीं', 'සමාවෙන්න': 'माफ कीजिए',
  };

  /// Maps Devanagari characters to their Latin equivalents.
  static const Map<String, String> _devanagariToLatin = {
    'अ': 'a', 'आ': 'aa', 'इ': 'i', 'ई': 'ii', 'उ': 'u', 'ऊ': 'uu',
    'ए': 'e', 'ऐ': 'ai', 'ओ': 'o', 'औ': 'au',
    'क': 'ka', 'ख': 'kha', 'ग': 'ga', 'घ': 'gha', 'ङ': 'nga',
    'च': 'cha', 'छ': 'chha', 'ज': 'ja', 'झ': 'jha', 'ञ': 'nya',
    'ट': 'ta', 'ठ': 'tha', 'ड': 'da', 'ढ': 'dha', 'ण': 'na',
    'त': 'ta', 'थ': 'tha', 'द': 'da', 'ध': 'dha', 'न': 'na',
    'प': 'pa', 'फ': 'pha', 'ब': 'ba', 'भ': 'bha', 'म': 'ma',
    'य': 'ya', 'र': 'ra', 'ल': 'la', 'व': 'va',
    'श': 'sha', 'ष': 'sha', 'स': 'sa', 'ह': 'ha',
    'ा': 'a', 'ि': 'i', 'ी': 'ee', 'ु': 'u', 'ू': 'oo', 'े': 'e', 'ै': 'ai', 'ो': 'o', 'ौ': 'au',
    '्': '', 'ं': 'n', 'ः': 'h',
  };

  /// Maps Sinhala characters to their Latin equivalents.
  static const Map<String, String> _sinhalaToLatin = {
    'අ': 'a', 'ආ': 'aa', 'ඉ': 'i', 'ඊ': 'ii', 'උ': 'u', 'ඌ': 'uu',
    'එ': 'e', 'ඒ': 'ee', 'ඔ': 'o', 'ඕ': 'oo',
    'ක': 'ka', 'ඛ': 'kha', 'ග': 'ga', 'ඝ': 'gha',
    'ච': 'cha', 'ඡ': 'chha', 'ජ': 'ja', 'ඣ': 'jha',
    'ට': 'ta', 'ඨ': 'tha', 'ඩ': 'da', 'ඪ': 'dha', 'ණ': 'na',
    'ත': 'ta', 'ථ': 'tha', 'ද': 'da', 'ධ': 'dha', 'න': 'na',
    'ප': 'pa', 'ඵ': 'pha', 'බ': 'ba', 'භ': 'bha', 'ම': 'ma',
    'ය': 'ya', 'ර': 'ra', 'ල': 'la', 'ව': 'va',
    'ශ': 'sha', 'ෂ': 'sha', 'ස': 'sa', 'හ': 'ha',
    'ා': 'a', 'ැ': 'ae', 'ෑ': 'ae', 'ි': 'i', 'ී': 'ii', 'ු': 'u', 'ූ': 'uu',
    'ෙ': 'e', 'ේ': 'ee', 'ෛ': 'ai', 'ො': 'o', 'ෝ': 'oo', 'ෞ': 'au',
    '්': '', 'ං': 'n',
  };

  /// Transliterates Sinhala script to Devanagari script.
  static String sinhalaToDevanagari(String text) {
    // 1. Semantic Mapping (Whole words)
    String processed = text;
    _semanticMap.forEach((sinhala, hindi) {
      processed = processed.replaceAll(RegExp('\\b$sinhala\\b'), hindi);
    });

    // 2. Clear phonetic mapping for the rest
    StringBuffer buffer = StringBuffer();
    for (int i = 0; i < processed.length; i++) {
      String char = processed[i];
      if (char.codeUnitAt(0) >= 0x0900 && char.codeUnitAt(0) <= 0x097F) {
        buffer.write(char);
        continue;
      }
      buffer.write(_sinhalaToDevanagari[char] ?? char);
    }
    return buffer.toString();
  }

  /// Transliterates Devanagari script to Latin script.
  static String devanagariToLatin(String text) {
    StringBuffer buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(_devanagariToLatin[text[i]] ?? text[i]);
    }
    return buffer.toString();
  }

  /// Transliterates Sinhala script to Latin script.
  static String sinhalaToLatin(String text) {
    StringBuffer buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(_sinhalaToLatin[text[i]] ?? text[i]);
    }
    return buffer.toString();
  }
}
