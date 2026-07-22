class SermonSearchResult {
  final String id;
  final String title;
  final String excerpt;
  final double similarityScore;

  SermonSearchResult({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.similarityScore,
  });

  factory SermonSearchResult.fromJson(Map<String, dynamic> json) {
    return SermonSearchResult(
      id: json['id'] as String,
      title: json['title'] as String? ?? 'Untitled Sermon',
      excerpt: json['excerpt'] as String? ?? '',
      similarityScore: (json['similarityScore'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
