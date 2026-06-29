import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/dummy_data.dart';
import '../data/user_profile_repository.dart';
import '../widgets/safe_bottom_nav.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final data = DummyDataRepository.livingRoom;
    final selectedRoom = UserProfileRepository.instance.selectedRoom;
    final alerts = data.alerts.where((a) {
      if (_filter == 'Critical') return a.severity == AlertSeverity.critical;
      if (_filter == 'Warning') return a.severity == AlertSeverity.warning;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F3),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          children: [
            const Text('Alert History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            Text('${selectedRoom.name} · ${data.alerts.where((e) => e.unread).length} unread · Push & in-app', style: const TextStyle(color: Color(0xFF8A8880), fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFECEAE5)),
            const SizedBox(height: 10),
            Row(
              children: [
                _FilterChip(text: 'All', selected: _filter == 'All', onTap: () => setState(() => _filter = 'All')),
                const SizedBox(width: 8),
                _FilterChip(text: '🔴 Critical', selected: _filter == 'Critical', onTap: () => setState(() => _filter = 'Critical')),
                const SizedBox(width: 8),
                _FilterChip(text: '🟡 Warning', selected: _filter == 'Warning', onTap: () => setState(() => _filter = 'Warning')),
              ],
            ),
            const SizedBox(height: 10),
            ...alerts.map((alert) {
              final palette = _paletteFor(alert.severity);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: palette.soft,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.border, width: 1.5),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(width: 8, height: 8, decoration: BoxDecoration(color: palette.main, shape: BoxShape.circle)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(alert.title, style: TextStyle(color: palette.text, fontWeight: FontWeight.w700, fontSize: 14))),
                          if (alert.unread)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: palette.main, borderRadius: BorderRadius.circular(8)),
                              child: const Text('UNREAD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 10)),
                            ),
                          const SizedBox(width: 6),
                          Text(alert.timeLabel, style: const TextStyle(color: Color(0xFFB8B6AE), fontWeight: FontWeight.w500, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(alert.message, style: const TextStyle(color: Color(0xFF8A8880), fontWeight: FontWeight.w500, fontSize: 13)),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: SafeBottomNav(
        currentRoute: AppRoutes.alerts,
        alertCount: data.alerts.where((a) => a.unread).length,
      ),
    );
  }

  RiskPalette _paletteFor(AlertSeverity severity) {
    switch (severity) {
      case AlertSeverity.critical:
        return const RiskPalette(main: Color(0xFFEF4444), soft: Color(0xFFFEF2F2), border: Color(0xFFFCA5A5), text: Color(0xFFB91C1C), label: Color(0xFFEF4444));
      case AlertSeverity.warning:
        return const RiskPalette(main: Color(0xFFF59E0B), soft: Color(0xFFFFFBEB), border: Color(0xFFFDE68A), text: Color(0xFFD97706), label: Color(0xFFF59E0B));
      case AlertSeverity.cleared:
        return const RiskPalette(main: Color(0xFF22C55E), soft: Color(0xFFF0FDF4), border: Color(0xFFBBF7D0), text: Color(0xFF15803D), label: Color(0xFF22C55E));
    }
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.text, required this.selected, required this.onTap});

  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFF59E0B) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? const Color(0xFFF59E0B) : const Color(0xFFECEAE5), width: 1.5),
        ),
        child: Text(text, style: TextStyle(color: selected ? Colors.white : const Color(0xFFB8B6AE), fontWeight: selected ? FontWeight.w700 : FontWeight.w600, fontSize: 12)),
      ),
    );
  }
}
