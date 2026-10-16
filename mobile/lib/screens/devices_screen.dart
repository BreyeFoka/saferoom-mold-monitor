import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/dummy_data.dart';
import '../widgets/safe_bottom_nav.dart';

class DevicesScreen extends StatefulWidget {
  const DevicesScreen({super.key});

  @override
  State<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends State<DevicesScreen> {
  late List<bool> _running;

  @override
  void initState() {
    super.initState();
    final devices = DummyDataRepository.livingRoom.devices;
    _running = devices.map((d) => d.running).toList();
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Devices', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    Text(data.roomName, style: const TextStyle(color: Color(0xFF8A8880), fontSize: 12, fontWeight: FontWeight.w500)),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    border: Border.all(color: const Color(0xFFBBF7D0), width: 1.5),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: const Row(
                    children: [
                      Icon(Icons.circle, size: 8, color: Color(0xFF22C55E)),
                      SizedBox(width: 6),
                      Text('AUTO ON', style: TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.w700, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFECEAE5)),
            const SizedBox(height: 14),
            ...List.generate(data.devices.length, (index) {
              final d = data.devices[index];
              final on = _running[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: on ? const Color(0xFFFFFBEB) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: on ? const Color(0xFFFDE68A) : const Color(0xFFECEAE5), width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: on ? const Color(0xFFFEF3C7) : const Color(0xFFF4F2ED),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(d.emoji, style: const TextStyle(fontSize: 22)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
                                Text(
                                  d.subtitle,
                                  style: TextStyle(color: on ? const Color(0xFFD97706) : const Color(0xFF94A3B8), fontWeight: FontWeight.w600, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: on,
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFFF59E0B),
                            onChanged: (value) => setState(() => _running[index] = value),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: ['Low', 'Medium', 'High']
                            .map(
                              (level) => Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(color: on && level == d.level ? const Color(0xFFF59E0B) : const Color(0xFFE2E8F0), width: 1.5),
                                ),
                                child: Text(
                                  level,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: on && level == d.level ? const Color(0xFFD97706) : const Color(0xFFC8C6BE),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(d.note, style: TextStyle(color: on ? const Color(0xFF92400E) : const Color(0xFFC8C6BE), fontSize: 11, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeBottomNav(
        currentRoute: AppRoutes.devices,
        alertCount: data.alerts.where((a) => a.unread).length,
      ),
    );
  }
}
