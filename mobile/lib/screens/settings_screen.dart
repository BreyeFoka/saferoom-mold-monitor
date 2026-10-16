import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/dummy_data.dart';
import '../widgets/safe_bottom_nav.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _temp;
  late double _humidity;
  late double _co2;
  late double _aqi;
  late bool _push;
  late bool _sound;

  @override
  void initState() {
    super.initState();
    final t = DummyDataRepository.livingRoom.thresholds;
    _temp = t.maxTemperature;
    _humidity = t.maxHumidity;
    _co2 = t.maxCo2.toDouble();
    _aqi = t.maxAqi.toDouble();
    _push = t.pushOnHighRisk;
    _sound = t.alertSound;
  }

  @override
  Widget build(BuildContext context) {
    final data = DummyDataRepository.livingRoom;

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
                  _RoomInfoTile(label: 'Room name', value: data.roomName),
                  const Divider(height: 1, color: Color(0xFFF4F2ED)),
                  _RoomInfoTile(label: 'Sensor device ID', value: data.deviceId),
                ],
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

class _RoomInfoTile extends StatelessWidget {
  const _RoomInfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF8A8880), fontWeight: FontWeight.w500, fontSize: 13)),
          Text(value, style: const TextStyle(color: Color(0xFF1A1917), fontWeight: FontWeight.w700, fontSize: 13)),
        ],
      ),
    );
  }
}
