/// String formatting helpers shared across employee views.
extension StringExtensions on String {
  /// Returns up to two uppercase initials for avatar placeholders.
  String get initials {
    final words = trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    if (words.isEmpty) return '?';
    if (words.length == 1) {
      return words.first.substring(0, words.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }

  /// Capitalizes the first character of the string.
  String get capitalized {
    final trimmed = trim();
    if (trimmed.isEmpty) return '';
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }
}
