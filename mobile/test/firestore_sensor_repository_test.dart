import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mold_detectiom/data/firestore_sensor_repository.dart';

Map<String, dynamic> doc(Map<String, dynamic> fields) => {'fields': fields};

Map<String, dynamic> reading({
  required String time,
  Object temperature = 24.5,
  Object humidity = 61.0,
}) => doc({
  'temperature': {'doubleValue': temperature},
  'humidity': {'doubleValue': humidity},
  'timestamp': {'timestampValue': time},
});

void main() {
  test('reads every page and returns readings oldest first', () async {
    final requested = <Uri>[];
    final client = MockClient((request) async {
      requested.add(request.url);
      final token = request.url.queryParameters['pageToken'];
      if (token == null) {
        return http.Response(
          jsonEncode({
            'documents': [reading(time: '2026-03-02T10:00:00Z')],
            'nextPageToken': 'page2',
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'documents': [
            reading(time: '2026-03-01T10:00:00Z', temperature: 20.0),
          ],
        }),
        200,
      );
    });

    final repo = FirestoreSensorRepository(projectId: 'demo', client: client);
    final readings = await repo.fetchAllReadings();

    expect(requested, hasLength(2));
    expect(
      requested.first.path,
      '/v1/projects/demo/databases/(default)/documents/sensor_data',
    );
    expect(requested.last.queryParameters['pageToken'], 'page2');
    expect(readings.map((r) => r.temperature), [20.0, 24.5]);
    expect(readings.first.time, DateTime.utc(2026, 3, 1, 10).toLocal());
  });

  test('accepts integerValue strings and defaults co2 and aqi to 0', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'documents': [
            doc({
              'temperature': {'integerValue': '23'},
              'humidity': {'integerValue': '70'},
              'timestamp': {'timestampValue': '2026-03-01T10:00:00Z'},
              'co2': {'doubleValue': 612.6},
            }),
          ],
        }),
        200,
      ),
    );

    final readings = await FirestoreSensorRepository(
      projectId: 'demo',
      client: client,
    ).fetchAllReadings();

    expect(readings, hasLength(1));
    expect(readings.single.temperature, 23.0);
    expect(readings.single.humidity, 70.0);
    expect(readings.single.co2, 613);
    expect(readings.single.aqi, 0);
  });

  test('skips documents with missing or malformed fields', () async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'documents': [
            {'name': 'no-fields'},
            doc({
              'humidity': {'doubleValue': 50},
              'timestamp': {'timestampValue': '2026-03-01T10:00:00Z'},
            }),
            reading(time: 'not a date'),
            reading(time: '2026-03-01T11:00:00Z', humidity: 'wet'),
            reading(time: '2026-03-01T12:00:00Z'),
          ],
        }),
        200,
      ),
    );

    final readings = await FirestoreSensorRepository(
      projectId: 'demo',
      client: client,
    ).fetchAllReadings();

    expect(readings, hasLength(1));
    expect(readings.single.time, DateTime.utc(2026, 3, 1, 12).toLocal());
  });

  test('returns an empty list for an empty collection', () async {
    final client = MockClient((_) async => http.Response('{}', 200));
    final readings = await FirestoreSensorRepository(
      projectId: 'demo',
      client: client,
    ).fetchAllReadings();
    expect(readings, isEmpty);
  });

  test('throws with the status code when Firestore refuses', () async {
    final client = MockClient(
      (_) async => http.Response('{"error":"denied"}', 403),
    );
    final repo = FirestoreSensorRepository(projectId: 'demo', client: client);
    await expectLater(
      repo.fetchAllReadings(),
      throwsA(predicate((e) => e.toString().contains('403'))),
    );
  });
}
