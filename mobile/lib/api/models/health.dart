import 'package:copycast_remote/api/json_fields.dart';

/// Answer of `GET /health`: the daemon is running.
class Health {
  const Health({required this.version, required this.uptimeSeconds});

  factory Health.fromJson(Json json) {
    return Health(
      version: requireField<String>(json, 'version'),
      uptimeSeconds: requireField<int>(json, 'uptime_seconds'),
    );
  }

  final String version;
  final int uptimeSeconds;
}
