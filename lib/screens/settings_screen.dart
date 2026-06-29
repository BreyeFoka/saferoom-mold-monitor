import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/dummy_data.dart';
import '../data/user_profile_repository.dart';
import '../widgets/safe_bottom_nav.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserProfileRepository _profileRepository = UserProfileRepository.instance;

  late double _temp;
  late double _humidity;
  late double _co2;
  late double _aqi;
  late bool _push;
  late bool _sound;
  late String _roomName;
  late String _sensorDeviceId;
  late String _nodeId;

  @override
  void initState() {
    super.initState();
    _syncFromSelectedRoom();
    _profileRepository.addListener(_handleProfileChanged);
  }

  @override
  void dispose() {
    _profileRepository.removeListener(_handleProfileChanged);
    super.dispose();
  }

  void _handleProfileChanged() {
    if (!mounted) {
      return;
    }
    setState(_syncFromSelectedRoom);
  }

  void _syncFromSelectedRoom() {
    final room = _profileRepository.selectedRoom;
    final t = room.thresholds;
    _temp = t.maxTemperature;
    _humidity = t.maxHumidity;
    _co2 = t.maxCo2.toDouble();
    _aqi = t.maxAqi.toDouble();
    _push = t.pushOnHighRisk;
    _sound = t.alertSound;
    _roomName = room.name;
    _sensorDeviceId = room.sensorDeviceId;
    _nodeId = room.nodeId;
  }

  Future<void> _saveSettings() async {
    final updatedThresholds = Thresholds(
      maxTemperature: _temp,
      maxHumidity: _humidity,
      maxCo2: _co2.round(),
      maxAqi: _aqi.round(),
      pushOnHighRisk: _push,
      alertSound: _sound,
    );

    await _profileRepository.updateSelectedRoomMeta(
      name: _roomName,
      sensorDeviceId: _sensorDeviceId,
      nodeId: _nodeId,
    );
    await _profileRepository.updateSelectedRoomThresholds(updatedThresholds);

    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Room settings saved.')),
    );
  }

  Future<void> _showAddRoomDialog() async {
    final nameController = TextEditingController();
    final sensorController = TextEditingController();
    final nodeController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Room'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Room name'),
              ),
              TextField(
                controller: sensorController,
                decoration: const InputDecoration(labelText: 'Sensor device ID'),
              ),
              TextField(
                controller: nodeController,
                decoration: const InputDecoration(labelText: 'ESP node ID'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                await _profileRepository.addRoom(
                  name: nameController.text,
                  sensorDeviceId: sensorController.text,
                  nodeId: nodeController.text,
                );

                if (!context.mounted) {
                  return;
                }
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('New room added.')),
                );
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );

    nameController.dispose();
    sensorController.dispose();
    nodeController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = DummyDataRepository.livingRoom;
    final selectedRoom = _profileRepository.selectedRoom;
    final rooms = _profileRepository.rooms;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          children: [
            const Text('Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const Text('Thresholds & notifications', style: TextStyle(color: Color(0xFF8A8880), fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFECEAE5)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFECEAE5), width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PHONE ID', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB8B6AE), letterSpacing: 1.5)),
                  const SizedBox(height: 6),
                  Text(_profileRepository.phoneId, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1917))),
                  const SizedBox(height: 12),
                  const Text('ACTIVE ROOM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB8B6AE), letterSpacing: 1.5)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedRoom.id,
                          items: rooms
                              .map(
                                (room) => DropdownMenuItem<String>(
                                  value: room.id,
                                  child: Text(room.name),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) {
                              return;
                            }
                            _profileRepository.selectRoom(value);
                          },
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _showAddRoomDialog,
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: 'Add room',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('SENSOR THRESHOLDS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB8B6AE), letterSpacing: 1.5)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFECEAE5), width: 1.5),
              ),
              child: Column(
                children: [
                  _ThresholdSlider(label: '🌡 Max Temperature', valueLabel: '${_temp.round()}°C', value: _temp, min: 18, max: 60, onChanged: (v) => setState(() => _temp = v)),
                  _ThresholdSlider(label: '💧 Max Humidity', valueLabel: '${_humidity.round()}%', value: _humidity, min: 0, max: 100, onChanged: (v) => setState(() => _humidity = v)),
                  _ThresholdSlider(label: '🌬 Max CO2', valueLabel: '${_co2.round()} ppm', value: _co2, min: 400, max: 2000, onChanged: (v) => setState(() => _co2 = v)),
                  _ThresholdSlider(label: '🌫 Max AQI', valueLabel: '${_aqi.round()}', value: _aqi, min: 0, max: 200, onChanged: (v) => setState(() => _aqi = v)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('NOTIFICATIONS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB8B6AE), letterSpacing: 1.5)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFECEAE5), width: 1.5),
              ),
              child: Column(
                children: [
                  _SettingsToggleTile(title: 'Push on HIGH RISK', subtitle: 'FCM - works when app is closed', value: _push, onChanged: (v) => setState(() => _push = v)),
                  const Divider(height: 1, color: Color(0xFFF4F2ED)),
                  _SettingsToggleTile(title: 'Alert sound', subtitle: 'Audible alarm on high risk', value: _sound, onChanged: (v) => setState(() => _sound = v)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text('ROOM', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFFB8B6AE), letterSpacing: 1.5)),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFECEAE5), width: 1.5),
              ),
              child: Column(
                children: [
                  _EditableRoomInfoTile(
                    label: 'Room name',
                    value: _roomName,
                    onChanged: (value) => setState(() => _roomName = value),
                  ),
                  const Divider(height: 1, color: Color(0xFFF4F2ED)),
                  _EditableRoomInfoTile(
                    label: 'Sensor device ID',
                    value: _sensorDeviceId,
                    onChanged: (value) => setState(() => _sensorDeviceId = value),
                  ),
                  const Divider(height: 1, color: Color(0xFFF4F2ED)),
                  _EditableRoomInfoTile(
                    label: 'ESP node ID',
                    value: _nodeId,
                    onChanged: (value) => setState(() => _nodeId = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saveSettings,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Room Settings'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeBottomNav(
        currentRoute: AppRoutes.settings,
        alertCount: data.alerts.where((a) => a.unread).length,
      ),
    );
  }
}

class _ThresholdSlider extends StatelessWidget {
  const _ThresholdSlider({required this.label, required this.valueLabel, required this.value, required this.min, required this.max, required this.onChanged});

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(color: Color(0xFF68675F), fontSize: 13, fontWeight: FontWeight.w600)),
              Text(valueLabel, style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13, fontWeight: FontWeight.w700)),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              activeTrackColor: const Color(0xFFF59E0B),
              inactiveTrackColor: const Color(0xFFF0EEE9),
              thumbColor: Colors.white,
              overlayShape: SliderComponentShape.noOverlay,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            ),
            child: Slider(value: value, min: min, max: max, onChanged: onChanged),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(min.round().toString(), style: const TextStyle(color: Color(0xFFC8C6BE), fontSize: 10, fontWeight: FontWeight.w600)),
                Text(max.round().toString(), style: const TextStyle(color: Color(0xFFC8C6BE), fontSize: 10, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsToggleTile extends StatelessWidget {
  const _SettingsToggleTile({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1917))),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Color(0xFFB8B6AE))),
      trailing: Switch(value: value, activeTrackColor: const Color(0xFF22C55E), activeThumbColor: Colors.white, onChanged: onChanged),
    );
  }
}

class _EditableRoomInfoTile extends StatelessWidget {
  const _EditableRoomInfoTile({required this.label, required this.value, required this.onChanged});

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(label, style: const TextStyle(color: Color(0xFF8A8880), fontWeight: FontWeight.w500, fontSize: 13)),
          ),
          SizedBox(
            width: 170,
            child: TextFormField(
              initialValue: value,
              textAlign: TextAlign.right,
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
              ),
              style: const TextStyle(color: Color(0xFF1A1917), fontWeight: FontWeight.w700, fontSize: 13),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
