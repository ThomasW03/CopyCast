/// What a collection groups, as named by the contract.
enum CollectionKind {
  series('series'),
  album('album'),
  podcast('podcast');

  const CollectionKind(this.wireName);

  /// The value sent and received over the API.
  final String wireName;

  /// Throws a [FormatException] for a kind the contract does not list.
  static CollectionKind fromWireName(String name) {
    for (final kind in values) {
      if (kind.wireName == name) return kind;
    }
    throw FormatException('Unknown collection kind "$name"');
  }
}
