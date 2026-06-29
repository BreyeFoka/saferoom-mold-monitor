import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dummy_data.dart';

class UserRoomProfile {
  const UserRoomProfile({
    required this.id,
    required this.name,
    required this.sensorDeviceId,
    required this.nodeId,
    required this.thresholds,
    required this.actuatorStates,
  });

  final String id;
  final String name;
  final String sensorDeviceId;
  final String nodeId;
  final Thresholds thresholds;
  final Map<String, bool> actuatorStates;

  UserRoomProfile copyWith({
    String? id,
    String? name,
    String? sensorDeviceId,
    String? nodeId,
    Thresholds? thresholds,
    Map<String, bool>? actuatorStates,
  }) {
    return UserRoomProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      sensorDeviceId: sensorDeviceId ?? this.sensorDeviceId,
      nodeId: nodeId ?? this.nodeId,
      thresholds: thresholds ?? this.thresholds,
      actuatorStates: actuatorStates ?? this.actuatorStates,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'sensorDeviceId': sensorDeviceId,
      'nodeId': nodeId,
      'thresholds': {
        'maxTemperature': thresholds.maxTemperature,
        'maxHumidity': thresholds.maxHumidity,
        'maxCo2': thresholds.maxCo2,
        'maxAqi': thresholds.maxAqi,
        'pushOnHighRisk': thresholds.pushOnHighRisk,
        'alertSound': thresholds.alertSound,
      },
      'actuatorStates': actuatorStates,
    };
  }

  factory UserRoomProfile.fromMap(Map<String, dynamic> map) {
    final thresholdsMap = (map['thresholds'] as Map?)?.cast<String, dynamic>() ??
        <String, dynamic>{};
    final actuatorStatesRaw =
        (map['actuatorStates'] as Map?)?.cast<String, dynamic>() ??
            <String, dynamic>{};

    return UserRoomProfile(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      sensorDeviceId: (map['sensorDeviceId'] ?? '').toString(),
      nodeId: (map['nodeId'] ?? '').toString(),
      thresholds: Thresholds(
        maxTemperature: (thresholdsMap['maxTemperature'] as num?)?.toDouble() ??
            35,
        maxHumidity: (thresholdsMap['maxHumidity'] as num?)?.toDouble() ?? 70,
        maxCo2: (thresholdsMap['maxCo2'] as num?)?.toInt() ?? 1000,
        maxAqi: (thresholdsMap['maxAqi'] as num?)?.toInt() ?? 100,
        pushOnHighRisk: (thresholdsMap['pushOnHighRisk'] as bool?) ?? true,
        alertSound: (thresholdsMap['alertSound'] as bool?) ?? true,
      ),
      actuatorStates: actuatorStatesRaw.map(
        (key, value) => MapEntry(key, value == true),
      ),
    );
  }
}

class UserProfileRepository extends ChangeNotifier {
  UserProfileRepository._();

  static final UserProfileRepository instance = UserProfileRepository._();

  static const _phoneIdKey = 'user_profile_phone_id';
  static const _profileKey = 'user_profile_payload_v1';

  late SharedPreferences _prefs;
  String _phoneId = '';
  String _selectedRoomId = '';
  List<UserRoomProfile> _rooms = const [];

  String get phoneId => _phoneId;

  List<UserRoomProfile> get rooms => List.unmodifiable(_rooms);

  UserRoomProfile get selectedRoom {
    final fallback = _rooms.first;
    return _rooms.where((room) => room.id == _selectedRoomId).firstOrNull ??
        fallback;
  }

  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();

    _phoneId = _prefs.getString(_phoneIdKey) ?? '';
    if (_phoneId.isEmpty) {
      _phoneId = _generatePhoneId();
      await _prefs.setString(_phoneIdKey, _phoneId);
    }

    final raw = _prefs.getString(_profileKey);
    if (raw == null || raw.isEmpty) {
      _rooms = [_defaultRoom()];
      _selectedRoomId = _rooms.first.id;
      await _saveProfile();
      return;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final selected = (decoded['selectedRoomId'] ?? '').toString();
      final roomsRaw = (decoded['rooms'] as List?) ?? const [];
      final parsedRooms = roomsRaw
          .whereType<Map>()
          .map((m) => UserRoomProfile.fromMap(m.cast<String, dynamic>()))
          .where((room) => room.id.isNotEmpty)
          .toList();

      _rooms = parsedRooms.isEmpty ? [_defaultRoom()] : parsedRooms;
      _selectedRoomId = _rooms.any((room) => room.id == selected)
          ? selected
          : _rooms.first.id;
    } catch (_) {
      _rooms = [_defaultRoom()];
      _selectedRoomId = _rooms.first.id;
      await _saveProfile();
    }
  }

  Future<void> selectRoom(String roomId) async {
    if (!_rooms.any((room) => room.id == roomId)) {
      return;
    }

    _selectedRoomId = roomId;
    await _saveProfile();
    notifyListeners();
  }

  Future<void> addRoom({
    required String name,
    required String sensorDeviceId,
    required String nodeId,
  }) async {
    final room = UserRoomProfile(
      id: _generateRoomId(),
      name: name.trim().isEmpty ? 'Room ${_rooms.length + 1}' : name.trim(),
      sensorDeviceId: sensorDeviceId.trim().isEmpty
          ? 'RM-${DateTime.now().millisecondsSinceEpoch}'
          : sensorDeviceId.trim(),
      nodeId: nodeId.trim().isEmpty
          ? 'esp32-room-${_rooms.length + 1}'
          : nodeId.trim(),
      thresholds: const Thresholds(
        maxTemperature: 35,
        maxHumidity: 70,
        maxCo2: 1000,
        maxAqi: 100,
        pushOnHighRisk: true,
        alertSound: true,
      ),
      actuatorStates: const {
        'fan': false,
        'humidifier': false,
      },
    );

    _rooms = [..._rooms, room];
    _selectedRoomId = room.id;
    await _saveProfile();
    notifyListeners();
  }

  Future<void> updateSelectedRoomThresholds(Thresholds thresholds) async {
    _updateSelectedRoom((room) => room.copyWith(thresholds: thresholds));
    await _saveProfile();
    notifyListeners();
  }

  Future<void> updateSelectedRoomMeta({
    required String name,
    required String sensorDeviceId,
    required String nodeId,
  }) async {
    _updateSelectedRoom(
      (room) => room.copyWith(
        name: name,
        sensorDeviceId: sensorDeviceId,
        nodeId: nodeId,
      ),
    );
    await _saveProfile();
    notifyListeners();
  }

  bool selectedRoomActuatorState(String actuator, {bool fallback = false}) {
    return selectedRoom.actuatorStates[actuator] ?? fallback;
  }

  Future<void> setSelectedRoomActuatorState(String actuator, bool turnOn) async {
    final normalized = actuator.toLowerCase();
    _updateSelectedRoom((room) {
      final updatedStates = Map<String, bool>.from(room.actuatorStates);
      updatedStates[normalized] = turnOn;
      return room.copyWith(actuatorStates: updatedStates);
    });

    await _saveProfile();
    notifyListeners();
  }

  void _updateSelectedRoom(UserRoomProfile Function(UserRoomProfile room) update) {
    _rooms = _rooms.map((room) {
      if (room.id != _selectedRoomId) {
        return room;
      }
      return update(room);
    }).toList();
  }

  Future<void> _saveProfile() async {
    final payload = {
      'selectedRoomId': _selectedRoomId,
      'rooms': _rooms.map((room) => room.toMap()).toList(),
    };
    await _prefs.setString(_profileKey, jsonEncode(payload));
  }

  UserRoomProfile _defaultRoom() {
    final room = DummyDataRepository.livingRoom;
    return UserRoomProfile(
      id: 'room-1',
      name: room.roomName,
      sensorDeviceId: room.deviceId,
      nodeId: 'esp32-room-1',
      thresholds: room.thresholds,
      actuatorStates: const {
        'fan': false,
        'humidifier': true,
      },
    );
  }

  String _generatePhoneId() {
    final random = Random.secure().nextInt(1 << 32).toRadixString(16);
    final ts = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    return 'phone-$ts-$random';
  }

  String _generateRoomId() {
    final random = Random.secure().nextInt(1 << 20).toRadixString(16);
    return 'room-${DateTime.now().millisecondsSinceEpoch}-$random';
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
