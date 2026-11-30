import 'dart:convert';

/// Defensive conversions for API values with inconsistent JSON types.
abstract final class JsonValue {
  static String string(dynamic value, {String fallback = ''}) {
    if (value == null) return fallback;
    final result = value.toString().trim();
    return result.isEmpty ? fallback : result;
  }

  static int? integer(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(string(value));
  }

  static double? decimal(dynamic value) {
    if (value is num) return value.toDouble();
    final normalized = string(value).replaceAll(RegExp(r'[^0-9.\-]'), '');
    return double.tryParse(normalized);
  }

  static bool? boolean(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    return switch (string(value).toLowerCase()) {
      'true' || '1' || 'yes' => true,
      'false' || '0' || 'no' => false,
      _ => null,
    };
  }

  static Map<String, dynamic>? map(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return value.cast<String, dynamic>();
    return null;
  }

  static List<dynamic> list(dynamic value) {
    if (value is List) return value;
    if (value is String && value.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is List) return decoded;
      } on FormatException {
        // Plain scalar values are valid but are not lists.
      }
    }
    return const [];
  }

  static List<String> stringList(dynamic value) => list(value)
      .map((item) {
        final itemMap = map(item);
        return string(
          itemMap?['url'] ?? itemMap?['image_url'] ?? itemMap?['path'] ?? item,
        );
      })
      .where((item) => item.isNotEmpty)
      .toList(growable: false);
}
