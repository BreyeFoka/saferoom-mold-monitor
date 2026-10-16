import 'package:flutter/material.dart';

import '../app_routes.dart';

class SafeBottomNav extends StatelessWidget {
  const SafeBottomNav({
    super.key,
    required this.currentRoute,
    this.alertCount = 0,
  });

  final String currentRoute;
  final int alertCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFECEAE5), width: 1.5)),
      ),
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 14),
      child: Row(
        children: [
          _BottomItem(
            icon: '🏠',
            label: 'HOME',
            active: currentRoute == AppRoutes.dashboardSafe ||
                currentRoute == AppRoutes.dashboardHighRisk,
            onTap: () => _go(context, AppRoutes.dashboardSafe),
          ),
          _BottomItem(
            icon: '📈',
            label: 'HISTORY',
            active: currentRoute == AppRoutes.history,
            onTap: () => _go(context, AppRoutes.history),
          ),
          _BottomItem(
            icon: '⚡',
            label: 'DEVICES',
            active: currentRoute == AppRoutes.devices,
            onTap: () => _go(context, AppRoutes.devices),
          ),
          _BottomItem(
            icon: '🔔',
            label: 'ALERTS',
            active: currentRoute == AppRoutes.alerts,
            badge: currentRoute != AppRoutes.alerts && alertCount > 0
                ? '$alertCount'
                : null,
            onTap: () => _go(context, AppRoutes.alerts),
          ),
          _BottomItem(
            icon: '⚙️',
            label: 'SETTINGS',
            active: currentRoute == AppRoutes.settings,
            onTap: () => _go(context, AppRoutes.settings),
          ),
        ],
      ),
    );
  }

  void _go(BuildContext context, String route) {
    if (route == currentRoute) return;
    Navigator.pushReplacementNamed(context, route);
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.badge,
  });

  final String icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(icon, style: TextStyle(fontSize: 20, color: active ? null : Colors.black26)),
                if (badge != null)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badge!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? const Color(0xFFF59E0B) : const Color(0xFFC8C6BE),
                letterSpacing: .4,
              ),
            ),
            SizedBox(
              height: 4,
              child: active
                  ? Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
                        shape: BoxShape.circle,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
