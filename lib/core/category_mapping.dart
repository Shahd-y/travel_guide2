const Map<String, String> backendCategoryIdsByType = {
  'hotel': '1',
  'restaurant': '2',
  'attraction': '3',
  'tour': '4',
};

const Map<String, String> backendCategoryTypesById = {
  '1': 'hotel',
  '2': 'restaurant',
  '3': 'attraction',
  '4': 'tour',
};

String backendCategoryIdFor({String? id, String? name, String? type}) {
  final trimmedId = id?.trim();
  if (trimmedId != null && trimmedId.isNotEmpty) {
    return trimmedId;
  }

  final normalizedType = normalizePlaceType(type ?? name);
  return backendCategoryIdsByType[normalizedType] ?? '';
}

String normalizePlaceType(String? value, {String? categoryId}) {
  final mappedType = backendCategoryTypesById[categoryId?.trim()];
  if (mappedType != null) {
    return mappedType;
  }

  final lower = value?.trim().toLowerCase() ?? '';
  if (lower.contains('restaurant') ||
      lower.contains('food') ||
      lower.contains('dining')) {
    return 'restaurant';
  }
  if (lower.contains('attraction') ||
      lower.contains('landmark') ||
      lower.contains('place')) {
    return 'attraction';
  }
  if (lower.contains('tour') ||
      lower.contains('trip') ||
      lower.contains('activity')) {
    return 'tour';
  }
  if (lower.contains('hotel') ||
      lower.contains('stay') ||
      lower.contains('accommodation')) {
    return 'hotel';
  }

  return lower.isEmpty ? 'hotel' : lower;
}
