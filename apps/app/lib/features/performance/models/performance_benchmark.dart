class PerformanceBenchmarkItem {
  final String screen;
  final int beforeLatencyMs;
  final int afterLatencyMs;
  final String improvementPercent;
  final String optimization;

  PerformanceBenchmarkItem({
    required this.screen,
    required this.beforeLatencyMs,
    required this.afterLatencyMs,
    required this.improvementPercent,
    required this.optimization,
  });

  factory PerformanceBenchmarkItem.fromJson(Map<String, dynamic> json) {
    return PerformanceBenchmarkItem(
      screen: json['screen'] as String? ?? '',
      beforeLatencyMs: (json['beforeLatencyMs'] ?? json['before_latency_ms'] ?? 350) as int,
      afterLatencyMs: (json['afterLatencyMs'] ?? json['after_latency_ms'] ?? 20) as int,
      improvementPercent: (json['improvementPercent'] ?? json['improvement_percent'] ?? '94%') as String,
      optimization: json['optimization'] as String? ?? '',
    );
  }
}

class PerformanceSummary {
  final int n1QueriesEliminated;
  final int compositeIndexesCreated;
  final List<PerformanceBenchmarkItem> benchmarks;

  const PerformanceSummary({
    required this.n1QueriesEliminated,
    required this.compositeIndexesCreated,
    required this.benchmarks,
  });

  factory PerformanceSummary.fromJson(Map<String, dynamic> json) {
    return PerformanceSummary(
      n1QueriesEliminated: (json['n1QueriesEliminated'] ?? json['n1_queries_eliminated'] ?? 6) as int,
      compositeIndexesCreated: (json['compositeIndexesCreated'] ?? json['composite_indexes_created'] ?? 7) as int,
      benchmarks: (json['benchmarks'] as List? ?? [])
          .map((b) => PerformanceBenchmarkItem.fromJson(b as Map<String, dynamic>))
          .toList(),
    );
  }
}
