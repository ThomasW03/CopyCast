/// A decoded JSON object.
typedef Json = Map<String, dynamic>;

/// Reads a field that the contract marks as required.
///
/// Throws a [FormatException] when the field is missing or has another type,
/// so a changed contract is reported instead of read as a wrong value.
T requireField<T>(Json json, String name) {
  final value = json[name];
  if (value is T) return value;
  throw FormatException('"$name" is missing or is not a $T', json);
}

/// Reads a field that may be absent or null.
T? optionalField<T>(Json json, String name) {
  final value = json[name];
  if (value == null) return null;
  if (value is T) return value;
  throw FormatException('"$name" is not a $T', json);
}

/// Checks that [value] is a JSON object.
Json asObject(Object? value) {
  if (value is Json) return value;
  throw FormatException('Expected a JSON object, got ${value.runtimeType}', value);
}

/// Checks that [value] is a JSON array of objects.
List<Json> asObjectList(Object? value) {
  if (value is! List) {
    throw FormatException('Expected a JSON array, got ${value.runtimeType}', value);
  }
  return value.map(asObject).toList();
}

/// Reads an optional date-time written as text, such as `2026-12-05T20:00:00Z`.
DateTime? optionalDateTime(Json json, String name) {
  final text = optionalField<String>(json, name);
  if (text == null) return null;
  final date = DateTime.tryParse(text);
  if (date == null) throw FormatException('"$name" is not a date-time', json);
  return date;
}
