import 'package:elites_circle_app/features/performance/models/performance_benchmark.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PerformanceRepository {
  PerformanceRepository({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<PerformanceSummary> fetchPerformanceSummary() async {
    final response = await _client.from('pg_query_latency_benchmarks').select('*');
    final list = response as List;

    if (list.isEmpty) {
      return const PerformanceSummary(
        n1QueriesEliminated: 0,
        compositeIndexesCreated: 0,
        benchmarks: [],
      );
    }

    final items = list.map((json) {
      final beforeStr = (json['before_latency'] as String? ?? '').replaceAll('ms', '');
      final afterStr = (json['after_latency'] as String? ?? '').replaceAll('ms', '');

      final before = int.tryParse(beforeStr) ?? 0;
      final after = int.tryParse(afterStr) ?? 0;
      final pct = before > 0 ? (((before - after) / before) * 100).toStringAsFixed(1) : '0';

      return PerformanceBenchmarkItem(
        screen: json['screen'] as String? ?? 'Screen',
        beforeLatencyMs: before,
        afterLatencyMs: after,
        improvementPercent: '$pct%',
        optimization: json['optimization'] as String? ?? 'Query optimization',
      );
    }).toList();

    return PerformanceSummary(
      n1QueriesEliminated: 0,
      compositeIndexesCreated: 0,
      benchmarks: items,
    );
  }
}
