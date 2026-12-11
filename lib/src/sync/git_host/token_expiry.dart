/// A stored token expiry (`2026-12-31`) or a full timestamp; null otherwise.
/// Shared by the git-hosting providers, which all keep `token_expires_at` in
/// their vault settings.
DateTime? parseTokenExpiry(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

/// The `yyyy-MM-dd` form a provider stores in its settings.
String formatTokenDate(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}
