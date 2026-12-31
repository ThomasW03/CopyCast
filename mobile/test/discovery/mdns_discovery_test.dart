import 'package:copycast_remote/discovery/mdns_discovery.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an IPv4 address is preferred', () {
    expect(MdnsDiscovery.pickHost(['2a01:cb0d::1', '192.168.1.28']), '192.168.1.28');
  });

  test('a global IPv6 address is used when there is no IPv4 one', () {
    expect(MdnsDiscovery.pickHost(['fe80::1', '2a01:cb0d::1']), '2a01:cb0d::1');
  });

  test('a link-local address alone cannot be used', () {
    expect(MdnsDiscovery.pickHost(['fe80::1']), isNull);
    expect(MdnsDiscovery.pickHost([]), isNull);
  });
}
