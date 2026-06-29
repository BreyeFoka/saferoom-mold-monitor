import 'dart:convert';

import 'package:http/http.dart' as http;

class EspControlRepository {
  const EspControlRepository({
    required this.baseUrl,
    required this.nodeId,
    this.commandPath = '/api/actuators/command',
    this.apiToken,
    http.Client? client,
  }) : _client = client;

  final String baseUrl;
  final String nodeId;
  final String commandPath;
  final String? apiToken;
  final http.Client? _client;

  Future<void> sendActuatorCommand({
    required String actuator,
    required bool turnOn,
  }) async {
    final client = _client ?? http.Client();
    final shouldCloseClient = _client == null;

    try {
      final path = commandPath.startsWith('/') ? commandPath : '/$commandPath';
      final uri = Uri.parse('$baseUrl$path');
      final response = await client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          if (apiToken != null && apiToken!.isNotEmpty)
            'Authorization': 'Bearer $apiToken',
        },
        body: jsonEncode({
          'nodeId': nodeId,
          'actuator': actuator,
          'command': turnOn ? 'ON' : 'OFF',
          'requestedAt': DateTime.now().toUtc().toIso8601String(),
          'source': 'mobile-app',
        }),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'ESP command failed (${response.statusCode}): ${response.body}',
        );
      }
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }
}
