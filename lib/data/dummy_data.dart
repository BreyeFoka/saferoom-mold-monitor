import 'package:flutter/material.dart';

enum AlertSeverity { critical, warning, cleared }

class SensorSnapshot {
  const SensorSnapshot({
    required this.time,
    required this.temperature,
    required this.humidity,
    required this.co2,
    required this.aqi,
  });

  final DateTime time;
  final double temperature;
  final double humidity;
  final int co2;
  final int aqi;

  factory SensorSnapshot.fromMap(Map<String, dynamic> map) {
    return SensorSnapshot(
      time: DateTime.parse(map['time'] as String),
      temperature: (map['temperature'] as num).toDouble(),
      humidity: (map['humidity'] as num).toDouble(),
      co2: (map['co2'] as num).toInt(),
      aqi: (map['aqi'] as num).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'time': time.toIso8601String(),
      'temperature': temperature,
      'humidity': humidity,
      'co2': co2,
      'aqi': aqi,
    };
  }
}

class DeviceState {
  const DeviceState({
    required this.name,
    required this.emoji,
    required this.subtitle,
    required this.running,
    required this.level,
    required this.note,
  });

  final String name;
  final String emoji;
  final String subtitle;
  final bool running;
  final String level;
  final String note;
}

class AlertLog {
  const AlertLog({
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.severity,
    required this.unread,
  });

  final String title;
  final String message;
  final String timeLabel;
  final AlertSeverity severity;
  final bool unread;
}

class Thresholds {
  const Thresholds({
    required this.maxTemperature,
    required this.maxHumidity,
    required this.maxCo2,
    required this.maxAqi,
    required this.pushOnHighRisk,
    required this.alertSound,
  });

  final double maxTemperature;
  final double maxHumidity;
  final int maxCo2;
  final int maxAqi;
  final bool pushOnHighRisk;
  final bool alertSound;
}

class RoomDataset {
  const RoomDataset({
    required this.roomName,
    required this.deviceId,
    required this.history,
    required this.alerts,
    required this.devices,
    required this.thresholds,
  });

  final String roomName;
  final String deviceId;
  final List<SensorSnapshot> history;
  final List<AlertLog> alerts;
  final List<DeviceState> devices;
  final Thresholds thresholds;

  SensorSnapshot get latest => history.last;
}

class DummyDataRepository {
  static RoomDataset get livingRoom => RoomDataset(
    roomName: 'Living Room',
    deviceId: 'RM-2024-001',
    history: _history,
    alerts: _alerts,
    devices: _devices,
    thresholds: const Thresholds(
      maxTemperature: 35,
      maxHumidity: 70,
      maxCo2: 1000,
      maxAqi: 100,
      pushOnHighRisk: true,
      alertSound: true,
    ),
  );

  static const List<DeviceState> _devices = [
    DeviceState(
      name: 'Ceiling Fan',
      emoji: '🌀',
      subtitle: 'Standby - awaiting trigger',
      running: false,
      level: 'Low',
      note: 'Last ran 2h ago - ran for 45 min',
    ),
    DeviceState(
      name: 'Dehumidifier',
      emoji: '💨',
      subtitle: 'Running - auto-triggered',
      running: true,
      level: 'High',
      note: 'Running 14 min - Tank 60% full',
    ),
  ];

  static const List<AlertLog> _alerts = [
    AlertLog(
      title: 'HIGH RISK',
      message: 'Humidity 83%, CO2 1540 ppm - ventilate room',
      timeLabel: '2h ago',
      severity: AlertSeverity.critical,
      unread: true,
    ),
    AlertLog(
      title: 'Elevated CO2',
      message: 'CO2 reached 812 ppm - above safe limit',
      timeLabel: '5h ago',
      severity: AlertSeverity.warning,
      unread: true,
    ),
    AlertLog(
      title: 'Status Cleared',
      message: 'Room returned to SAFE - all sensors normal',
      timeLabel: '6h ago',
      severity: AlertSeverity.cleared,
      unread: false,
    ),
    AlertLog(
      title: 'Temp Warning',
      message: 'Temperature exceeded 30C threshold',
      timeLabel: 'Yesterday',
      severity: AlertSeverity.warning,
      unread: false,
    ),
  ];

  static final List<SensorSnapshot> _history = [
    for (final row in _historyRows) SensorSnapshot.fromMap(row),
  ];

  // 24h timeline at 3h steps, includes high-risk period and recovery.
  static final List<Map<String, dynamic>> _historyRows = [
    {
      'time': DateTime(2026, 6, 27, 0).toIso8601String(),
      'temperature': 21.1,
      'humidity': 44.0,
      'co2': 560,
      'aqi': 26,
    },
    {
      'time': DateTime(2026, 6, 27, 3).toIso8601String(),
      'temperature': 20.4,
      'humidity': 42.0,
      'co2': 520,
      'aqi': 24,
    },
    {
      'time': DateTime(2026, 6, 27, 6).toIso8601String(),
      'temperature': 19.8,
      'humidity': 38.0,
      'co2': 480,
      'aqi': 22,
    },
    {
      'time': DateTime(2026, 6, 27, 9).toIso8601String(),
      'temperature': 22.6,
      'humidity': 50.0,
      'co2': 610,
      'aqi': 28,
    },
    {
      'time': DateTime(2026, 6, 27, 12).toIso8601String(),
      'temperature': 26.8,
      'humidity': 62.0,
      'co2': 830,
      'aqi': 32,
    },
    {
      'time': DateTime(2026, 6, 27, 15).toIso8601String(),
      'temperature': 30.5,
      'humidity': 74.0,
      'co2': 1120,
      'aqi': 37,
    },
    {
      'time': DateTime(2026, 6, 27, 18).toIso8601String(),
      'temperature': 34.1,
      'humidity': 83.0,
      'co2': 1540,
      'aqi': 41,
    },
    {
      'time': DateTime(2026, 6, 27, 21).toIso8601String(),
      'temperature': 27.2,
      'humidity': 60.0,
      'co2': 940,
      'aqi': 36,
    },
    {
      'time': DateTime(2026, 6, 28, 0).toIso8601String(),
      'temperature': 22.3,
      'humidity': 45.0,
      'co2': 812,
      'aqi': 32,
    },
  ];
}

class RiskPalette {
  const RiskPalette({
    required this.main,
    required this.soft,
    required this.border,
    required this.text,
    required this.label,
  });

  final Color main;
  final Color soft;
  final Color border;
  final Color text;
  final Color label;
}
