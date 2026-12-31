import 'package:copycast_remote/api/json_fields.dart';

/// A pairing started by a device. The code is shown on the living-room screen.
class PairingRequest {
  const PairingRequest({required this.requestId, required this.expiresInSeconds});

  factory PairingRequest.fromJson(Json json) {
    return PairingRequest(
      requestId: requireField<String>(json, 'request_id'),
      expiresInSeconds: requireField<int>(json, 'expires_in_seconds'),
    );
  }

  final String requestId;
  final int expiresInSeconds;
}

/// The secret a paired device sends with every request.
class PairingToken {
  const PairingToken(this.token);

  factory PairingToken.fromJson(Json json) {
    return PairingToken(requireField<String>(json, 'token'));
  }

  final String token;
}
