/// What a media item is, as named by the contract.
enum MediaKind {
  movie('movie'),
  episode('episode'),
  track('track'),
  podcastEpisode('podcast_episode');

  const MediaKind(this.wireName);

  /// The value sent and received over the API.
  final String wireName;

  /// Throws a [FormatException] for a kind the contract does not list.
  static MediaKind fromWireName(String name) {
    for (final kind in values) {
      if (kind.wireName == name) return kind;
    }
    throw FormatException('Unknown media kind "$name"');
  }
}
