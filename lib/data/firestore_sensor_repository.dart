import 'dart:convert';

import 'package:http/http.dart' as http;

import 'dummy_data.dart';

class FirestoreSensorRepository {
  const FirestoreSensorRepository({
    required this.projectId,
    this.collection = 'sensor_data',
    this.pageSize = 200,
    http.Client? client,
  }) : _client = client;

  final String projectId;
  final String collection;
  final int pageSize;
  final http.Client? _client;

  Future<List<SensorSnapshot>> fetchAllReadings() async {
    final client = _client ?? http.Client();
    final shouldCloseClient = _client == null;

    try {
      final readings = <SensorSnapshot>[];
      String? pageToken;

      do {
        final query = {
          'pageSize': '$pageSize',
          if (pageToken?.isNotEmpty ?? false) 'pageToken': pageToken!,
        };

        final uri = Uri.https(
          'firestore.googleapis.com',
          '/v1/projects/$projectId/databases/(default)/documents/$collection',
          query,
        );

        final response = await client.get(uri);
        if (response.statusCode != 200) {
          throw Exception(
            'Firestore request failed (${response.statusCode}): ${response.body}',
          );
        }

        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final docs =
            (decoded['documents'] as List<dynamic>? ?? const <dynamic>[])
                .cast<Map<String, dynamic>>();

        for (final doc in docs) {
          final parsed = _fromFirestoreDocument(doc);
          if (parsed != null) {
            readings.add(parsed);
          }
        }

        pageToken = decoded['nextPageToken'] as String?;
      } while (pageToken != null && pageToken.isNotEmpty);

      readings.sort((a, b) => a.time.compareTo(b.time));
      return readings;
    } finally {
      if (shouldCloseClient) {
        client.close();
      }
    }
  }

  SensorSnapshot? _fromFirestoreDocument(Map<String, dynamic> doc) {
    final fields = doc['fields'] as Map<String, dynamic>?;
    if (fields == null) {
      return null;
    }

    final temperature = _readDouble(fields['temperature']);
    final humidity = _readDouble(fields['humidity']);
    final time = _readTimestamp(fields['timestamp']);
    if (temperature == null || humidity == null || time == null) {
      return null;
    }

    return SensorSnapshot(
      time: time,
      temperature: temperature,
      humidity: humidity,
      co2: (_readDouble(fields['co2']) ?? 0).round(),
      aqi: (_readDouble(fields['aqi']) ?? 0).round(),
    );
  }

  double? _readDouble(dynamic firestoreField) {
    if (firestoreField is! Map<String, dynamic>) {
      return null;
    }
    final value =
        firestoreField['doubleValue'] ?? firestoreField['integerValue'];
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  DateTime? _readTimestamp(dynamic firestoreField) {
    if (firestoreField is! Map<String, dynamic>) {
      return null;
    }
    final raw = firestoreField['timestampValue'];
    if (raw is! String) {
      return null;
    }
    final parsed = DateTime.tryParse(raw);
    return parsed?.toLocal();
  }
}
