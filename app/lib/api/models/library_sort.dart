/// The order of a library list, as named by the contract.
enum LibrarySort {
  title('title'),

  /// The newest first.
  added('added');

  const LibrarySort(this.wireName);

  /// The value sent over the API.
  final String wireName;
}
