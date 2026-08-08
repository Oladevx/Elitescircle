class ScriptureVerse {
  final String reference;
  final String text;

  ScriptureVerse({required this.reference, required this.text});

  factory ScriptureVerse.fromJson(Map<String, dynamic> json) {
    return ScriptureVerse(
      reference: json['reference'] as String? ?? '',
      text: json['text'] as String? ?? '',
    );
  }
}

class PrayerSuggestion {
  final String topic;
  final List<ScriptureVerse> suggestedScriptures;
  final List<String> prayerPoints;
  final String disclaimer;
  final String userTier;
  final int remainingDailyCalls;

  PrayerSuggestion({
    required this.topic,
    required this.suggestedScriptures,
    required this.prayerPoints,
    required this.disclaimer,
    required this.userTier,
    required this.remainingDailyCalls,
  });

  factory PrayerSuggestion.fromJson(Map<String, dynamic> json) {
    return PrayerSuggestion(
      topic: json['topic'] as String? ?? '',
      suggestedScriptures: (json['suggestedScriptures'] as List? ?? [])
          .map((v) => ScriptureVerse.fromJson(v as Map<String, dynamic>))
          .toList(),
      prayerPoints: (json['prayerPoints'] as List? ?? []).map((p) => p.toString()).toList(),
      disclaimer: json['disclaimer'] as String? ??
          '⚠️ SCRIPTURAL VERIFICATION & PASTORAL DISCLAIMER: Please verify all AI-generated verse suggestions against Scripture and seek pastoral guidance from your mentor or local church leadership.',
      userTier: json['userTier'] as String? ?? 'starter',
      remainingDailyCalls: json['remainingDailyCalls'] as int? ?? 10,
    );
  }
}

class SermonSearchResult {
  final String id;
  final String mentorId;
  final String productId;
  final String title;
  final String transcriptChunk;

  SermonSearchResult({
    required this.id,
    required this.mentorId,
    required this.productId,
    required this.title,
    required this.transcriptChunk,
  });

  factory SermonSearchResult.fromJson(Map<String, dynamic> json) {
    return SermonSearchResult(
      id: json['id'] as String? ?? '',
      mentorId: (json['mentorId'] ?? json['mentor_id'] ?? '') as String,
      productId: (json['productId'] ?? json['product_id'] ?? '') as String,
      title: json['title'] as String? ?? '',
      transcriptChunk: (json['transcriptChunk'] ?? json['transcript_chunk'] ?? '') as String,
    );
  }
}
