import 'dart:async';

import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/dummy_data.dart';
import '../data/firestore_sensor_repository.dart';
import '../data/user_profile_repository.dart';
import '../widgets/safe_bottom_nav.dart';

class DashboardSafeScreen extends StatefulWidget {
  const DashboardSafeScreen({super.key});

  @override
  State<DashboardSafeScreen> createState() => _DashboardSafeScreenState();
}

class _DashboardSafeScreenState extends State<DashboardSafeScreen> {
  static const _projectId = 'mold-project-c5244';

  final FirestoreSensorRepository _repository = const FirestoreSensorRepository(
    projectId: _projectId,
  );

  late final Timer _refreshTimer;
  List<SensorSnapshot> _history = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReadings();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => _loadReadings(),
    );
  }

  @override
  void dispose() {
    _refreshTimer.cancel();
    super.dispose();
  }

  Future<void> _loadReadings() async {
    try {
      final readings = await _repository.fetchAllReadings();
      if (!mounted) return;

      setState(() {
        if (readings.isNotEmpty) {
          _history = readings;
          _error = null;
        } else {
          _error = 'No Firestore readings found yet.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Live data unavailable. Showing fallback sample.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallbackData = DummyDataRepository.livingRoom;
    final selectedRoom = UserProfileRepository.instance.selectedRoom;
    final history = _history.isEmpty ? fallbackData.history : _history;
    final snapshot = history.last;
    final data = fallbackData;
    final thresholds = selectedRoom.thresholds;

    final tempStatus = snapshot.temperature <= thresholds.maxTemperature
        ? '● Normal'
        : '▲ High';
    final humidityStatus = snapshot.humidity <= thresholds.maxHumidity
        ? '● Normal'
        : '▲ High';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Center(
                      child: Text('🏠', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'SafeRoom',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1A1917),
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '${selectedRoom.name} ▾',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF8A8880),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const _LiveDot(color: Color(0xFF22C55E)),
                            const SizedBox(width: 4),
                            const Text(
                              'LIVE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF22C55E),
                                letterSpacing: .7,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _HeaderAction(
                    label: '🔔',
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.dashboardHighRisk,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _HeaderAction(
                    label: '⚙',
                    onPressed: () => Navigator.pushReplacementNamed(
                      context,
                      AppRoutes.settings,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Divider(height: 1, color: Color(0xFFECEAE5)),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                children: [
                  if (_error != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xFF92400E),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        colors: [Color(0xFFF0FDF4), Color(0xFFF8F7F3)],
                        radius: .9,
                      ),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'ROOM STATUS',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFB8B6AE),
                            letterSpacing: 2.4,
                          ),
                        ),
                        SizedBox(height: 8),
                        _StatusRing(isHighRisk: false),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 1.22,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [
                      _SensorTile(
                        title: 'TEMP',
                        value: snapshot.temperature.toStringAsFixed(1),
                        unit: '°C',
                        status: tempStatus,
                        warning: tempStatus != '● Normal',
                      ),
                      _SensorTile(
                        title: 'HUMIDITY',
                        value: '${snapshot.humidity.round()}',
                        unit: '%',
                        status: humidityStatus,
                        warning: humidityStatus != '● Normal',
                      ),
                      const _SensorTile(
                        title: 'CO2',
                        value: '812',
                        unit: 'ppm',
                        status: '▲ Elevated',
                        warning: true,
                      ),
                      const _SensorTile(
                        title: 'AQI',
                        value: '32',
                        unit: '',
                        status: '● Good',
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Expanded(
                        child: _DevicePill(
                          emoji: '🌀',
                          title: 'FAN',
                          subtitle: 'Standby',
                          running: false,
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: _DevicePill(
                          emoji: '💨',
                          title: 'DEHUMIDIFIER',
                          subtitle: 'Running',
                          running: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeBottomNav(
        currentRoute: AppRoutes.dashboardSafe,
        alertCount: data.alerts.where((a) => a.unread).length,
      ),
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(11),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: const Color(0xFFECEAE5), width: 1.5),
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

class _StatusRing extends StatelessWidget {
  const _StatusRing({required this.isHighRisk});

  final bool isHighRisk;

  @override
  Widget build(BuildContext context) {
    final color = isHighRisk
        ? const Color(0xFFEF4444)
        : const Color(0xFF22C55E);
    final soft = isHighRisk ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4);
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 188,
            height: 188,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 14,
              backgroundColor: isHighRisk
                  ? const Color(0xFFFEE2E2)
                  : const Color(0xFFDCFCE7),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Container(
            width: 154,
            height: 154,
            decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  isHighRisk ? 'HIGH RISK' : 'SAFE',
                  style: TextStyle(
                    color: isHighRisk
                        ? const Color(0xFFB91C1C)
                        : const Color(0xFF15803D),
                    fontWeight: FontWeight.w800,
                    fontSize: isHighRisk ? 23 : 36,
                  ),
                ),
                Text(
                  isHighRisk
                      ? 'Ventilate room\nimmediately'
                      : 'ALL SENSORS NORMAL',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isHighRisk
                        ? const Color(0xFFEF4444)
                        : const Color(0xFF4ADE80),
                    fontWeight: FontWeight.w600,
                    fontSize: isHighRisk ? 12 : 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveDot extends StatelessWidget {
  const _LiveDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _SensorTile extends StatelessWidget {
  const _SensorTile({
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    this.warning = false,
  });

  final String title;
  final String value;
  final String unit;
  final String status;
  final bool warning;
  @override
  Widget build(BuildContext context) {
    final border = warning ? const Color(0xFFFDE68A) : const Color(0xFFECEAE5);
    final bg = warning ? const Color(0xFFFFFBEB) : Colors.white;
    final primary = warning ? const Color(0xFFD97706) : const Color(0xFF1A1917);
    final accent = warning ? const Color(0xFFF59E0B) : const Color(0xFF22C55E);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFB8B6AE),
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                  letterSpacing: .6,
                ),
              ),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const Spacer(),
          RichText(
            text: TextSpan(
              text: value,
              style: TextStyle(
                color: primary,
                fontWeight: FontWeight.w700,
                fontSize: 27,
                letterSpacing: -1,
              ),
              children: [
                TextSpan(
                  text: unit.isEmpty ? '' : ' $unit',
                  style: TextStyle(
                    color: warning ? primary : const Color(0xFF8A8880),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                    letterSpacing: 0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status,
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _DevicePill extends StatelessWidget {
  const _DevicePill({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.running,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final bool running;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: running ? const Color(0xFFFFFBEB) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: running ? const Color(0xFFFDE68A) : const Color(0xFFECEAE5),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: running
                  ? const Color(0xFFFEF3C7)
                  : const Color(0xFFF4F2ED),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 17)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFFB8B6AE),
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .8,
                  ),
                ),
                Text(
                  subtitle,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: running
                        ? const Color(0xFFD97706)
                        : const Color(0xFF94A3B8),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
