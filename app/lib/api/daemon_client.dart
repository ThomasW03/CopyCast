import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:copycast_app/api/errors.dart';
import 'package:copycast_app/api/models/collection.dart';
import 'package:copycast_app/api/models/collection_kind.dart';
import 'package:copycast_app/api/json_fields.dart';
import 'package:copycast_app/api/models/health.dart';
import 'package:copycast_app/api/models/library_sort.dart';
import 'package:copycast_app/api/models/media_item.dart';
import 'package:copycast_app/api/models/media_kind.dart';
import 'package:copycast_app/api/models/pairing.dart';
import 'package:copycast_app/api/models/playback_command.dart';
import 'package:copycast_app/api/models/playback_state.dart';
import 'package:http/http.dart' as http;

/// Calls the routes of the daemon's control API (`contracts/openapi.yaml`).
///
/// Every method throws a [DaemonException]: [ConnectionException] when the
/// daemon does not answer, [ApiException] when it answers with an error, and
/// [MalformedResponseException] when the answer does not match the contract.
class DaemonClient {
  DaemonClient({
    required this.baseUrl,
    this.token,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 10),
  }) : _http = httpClient ?? http.Client();

  /// The routes start here, for example `http://127.0.0.1:7878/api/v1`.
  final Uri baseUrl;

  /// Sent as a bearer token with every request once the device is paired.
  String? token;

  final Duration timeout;
  final http.Client _http;

  Future<Health> health() => _get('/health', (json) => Health.fromJson(asObject(json)));

  /// [resume] keeps the items with a saved position; [sort] and [limit] shape the list.
  Future<List<MediaItem>> listLibraryItems({
    MediaKind? kind,
    bool? resume,
    LibrarySort? sort,
    int? limit,
  }) {
    final query = <String, String>{
      if (kind != null) 'kind': kind.wireName,
      if (resume != null) 'resume': '$resume',
      if (sort != null) 'sort': sort.wireName,
      if (limit != null) 'limit': '$limit',
    };
    return _get('/library/items', _mediaItems, query: query.isEmpty ? null : query);
  }

  Future<MediaItem> getLibraryItem(int id) {
    return _get('/library/items/$id', (json) => MediaItem.fromJson(asObject(json)));
  }

  Future<List<Collection>> listCollections({CollectionKind? kind}) {
    final query = kind == null ? null : {'kind': kind.wireName};
    return _get('/library/collections', _collections, query: query);
  }

  Future<Collection> getCollection(int id) {
    return _get('/library/collections/$id', (json) => Collection.fromJson(asObject(json)));
  }

  /// The items of a collection. [season] is for series only.
  Future<List<MediaItem>> listCollectionItems(int collectionId, {int? season}) {
    final query = season == null ? null : {'season': '$season'};
    return _get('/library/collections/$collectionId/items', _mediaItems, query: query);
  }

  /// The file of a media item, read by the player. Send it with [mediaHeaders].
  Uri streamUri(int itemId) => _uri('/library/items/$itemId/stream');

  /// The headers the player sends with the stream: the bearer token once paired.
  Map<String, String> get mediaHeaders => {if (token != null) 'Authorization': 'Bearer $token'};

  Future<PlaybackState> getPlayback() {
    return _get('/playback', (json) => PlaybackState.fromJson(asObject(json)));
  }

  Future<void> sendPlaybackCommand(PlaybackCommand command) async {
    await _send(() => _http.post(_uri('/playback/commands'), headers: _headers(json: true), body: jsonEncode(command.toJson())));
  }

  Future<List<MediaItem>> getQueue() => _get('/queue', _mediaItems);

  Future<PairingRequest> createPairingRequest(String deviceName) {
    return _post(
      '/pairing/requests',
      {'device_name': deviceName},
      (json) => PairingRequest.fromJson(asObject(json)),
    );
  }

  Future<PairingToken> confirmPairingRequest(String requestId, String code) {
    return _post(
      '/pairing/requests/${Uri.encodeComponent(requestId)}/confirm',
      {'code': code},
      (json) => PairingToken.fromJson(asObject(json)),
    );
  }

  /// Releases the connections. The client cannot be used afterwards.
  void close() => _http.close();

  List<MediaItem> _mediaItems(Object? json) {
    return asObjectList(json).map(MediaItem.fromJson).toList();
  }

  List<Collection> _collections(Object? json) {
    return asObjectList(json).map(Collection.fromJson).toList();
  }

  Future<T> _get<T>(String path, T Function(Object? json) parse, {Map<String, String>? query}) async {
    final response = await _send(() => _http.get(_uri(path, query), headers: _headers()));
    return _parse(response, parse);
  }

  Future<T> _post<T>(String path, Json body, T Function(Object? json) parse) async {
    final response = await _send(() => _http.post(_uri(path), headers: _headers(json: true), body: jsonEncode(body)));
    return _parse(response, parse);
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    return baseUrl.replace(path: '${baseUrl.path}$path', queryParameters: query);
  }

  Map<String, String> _headers({bool json = false}) {
    return {
      'Accept': 'application/json',
      if (json) 'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Sends a request and returns the answer, or throws when it failed.
  Future<http.Response> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(timeout);
    } on TimeoutException {
      throw ConnectionException('The daemon did not answer within ${timeout.inSeconds} s');
    } on SocketException catch (error) {
      throw ConnectionException('Cannot reach the daemon: ${error.message}');
    } on http.ClientException catch (error) {
      throw ConnectionException('Cannot reach the daemon: ${error.message}');
    }
    if (response.statusCode >= 400) throw _apiException(response);
    return response;
  }

  T _parse<T>(http.Response response, T Function(Object? json) parse) {
    try {
      return parse(jsonDecode(utf8.decode(response.bodyBytes)));
    } on FormatException catch (error) {
      throw MalformedResponseException('The answer does not match the contract: ${error.message}');
    }
  }

  /// Reads the contract's error body. The daemon does not always send one
  /// (see issue #11), so a plain text body is kept as the message.
  ApiException _apiException(http.Response response) {
    final text = utf8.decode(response.bodyBytes, allowMalformed: true).trim();
    try {
      final body = asObject(jsonDecode(text));
      return ApiException(
        statusCode: response.statusCode,
        code: requireField<String>(body, 'code'),
        message: requireField<String>(body, 'message'),
      );
    } on FormatException {
      return ApiException(
        statusCode: response.statusCode,
        code: 'unknown',
        message: text.isEmpty ? (response.reasonPhrase ?? 'Request failed') : text,
      );
    }
  }
}
