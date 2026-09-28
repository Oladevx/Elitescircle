import 'package:intl/intl.dart';

/// Fail-safe date parsing — never throws [FormatException].
DateTime safeParseDateTime(dynamic raw, {DateTime? fallback}) {
  if (raw == null) return fallback ?? DateTime.now();
  if (raw is DateTime) return raw;
  return DateTime.tryParse(raw.toString()) ?? fallback ?? DateTime.now();
}

/// Nullable variant — returns null instead of falling back to now.
DateTime? tryParseDateTime(dynamic raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw;
  final s = raw.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}

/// Fail-safe URI parsing — returns null instead of throwing.
Uri? tryParseUri(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  return Uri.tryParse(raw.trim());
}

/// Locale-aware currency formatting with fallback — never hardcoded `$`.
String formatCents(int cents, {String currency = 'USD'}) {
  try {
    return NumberFormat.simpleCurrency(name: currency).format(cents / 100);
  } catch (_) {
    return '${(cents / 100).toStringAsFixed(2)} $currency';
  }
}

/// Masks a sensitive URL (signed URLs) for display — never render raw secret.
String maskUrl(String url, {int visibleChars = 24}) {
  if (url.length <= visibleChars) return '•••masked•••';
  return '${url.substring(0, visibleChars)}•••masked•••';
}
