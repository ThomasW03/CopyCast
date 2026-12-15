import 'package:copycast_app/api/api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final base = Uri.parse('http://127.0.0.1:7878/api/v1');

  test('the stream of an item is under the API prefix', () {
    final client = DaemonClient(baseUrl: base);

    expect(client.streamUri(4).toString(), 'http://127.0.0.1:7878/api/v1/library/items/4/stream');
  });

  test('the player sends no token before the device is paired', () {
    final client = DaemonClient(baseUrl: base);

    expect(client.mediaHeaders, isEmpty);
  });

  test('the player sends the bearer token once the device is paired', () {
    final client = DaemonClient(baseUrl: base)..token = 'secret-token';

    expect(client.mediaHeaders, {'Authorization': 'Bearer secret-token'});
  });
}
