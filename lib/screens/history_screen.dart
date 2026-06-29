import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_routes.dart';
import '../data/dummy_data.dart';
import '../data/firestore_sensor_repository.dart';
import '../data/user_profile_repository.dart';
import '../widgets/safe_bottom_nav.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  static const _projectId = 'mold-project-c5244';

  final FirestoreSensorRepository _repository = const FirestoreSensorRepository(
    projectId: _projectId,
  );

  late final Timer _refreshTimer;
  List<SensorSnapshot> _history = const [];
  String? _error;

  String _range = '24H';
  String _metric = 'Humidity';

  @override
  void initState() {
    super.initState();
    _loadReadings();
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 15),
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
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to fetch live history. Showing sample data.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fallbackData = DummyDataRepository.livingRoom;
    final selectedRoom = UserProfileRepository.instance.selectedRoom;
    final history = _history.isEmpty ? fallbackData.history : _history;
    final latest = history.last;
    final humidity = history.map((e) => e.humidity).toList();
    final temp = history.map((e) => e.temperature).toList();
    final data = fallbackData;

    final isHumidity = _metric == 'Humidity';
    final selectedPoints = isHumidity ? humidity : temp;
    final minValue = selectedPoints.reduce(math.min);
    final maxValue = selectedPoints.reduce(math.max);
    final avgValue =
      selectedPoints.reduce((a, b) => a + b) / selectedPoints.length;

    final chartTitle = isHumidity ? 'Humidity %' : 'Temperature °C';
    final chartNowLabel = isHumidity
      ? 'Now: ${latest.humidity.round()}%'
      : 'Now: ${latest.temperature.toStringAsFixed(1)}°C';
    final chartLineColor = isHumidity
      ? const Color(0xFF3B82F6)
      : const Color(0xFFF59E0B);
    final chartFillColor = isHumidity
      ? const Color(0xFFDDEBFF)
      : const Color(0xFFFEF3C7);
    final chartMinY = isHumidity ? 35.0 : 18.0;
    final chartMaxY = isHumidity ? 90.0 : 34.0;
    final unitSuffix = isHumidity ? '%' : '°C';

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
                    const Text(
                      'Data History',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1917),
                      ),
                    ),
                    Text(
                      selectedRoom.name,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF8A8880),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color: const Color(0xFFECEAE5),
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Row(
                    children: ['24H', '7D', '30D']
                        .map(
                          (item) => GestureDetector(
                            onTap: () => setState(() => _range = item),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _range == item
                                    ? const Color(0xFFF59E0B)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Text(
                                item,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _range == item
                                      ? Colors.white
                                      : const Color(0xFFC8C6BE),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFECEAE5)),
            const SizedBox(height: 4),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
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
              ),
            Row(
              children: [
                _MetricTab(
                  label: '💧 Humidity',
                  selected: _metric == 'Humidity',
                  onTap: () => setState(() => _metric = 'Humidity'),
                ),
                _MetricTab(
                  label: '🌡 Temp',
                  selected: _metric == 'Temp',
                  onTap: () => setState(() => _metric = 'Temp'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ChartCard(
              title: chartTitle,
              nowLabel: chartNowLabel,
              lineColor: chartLineColor,
              fillColor: chartFillColor,
              points: selectedPoints,
              minY: chartMinY,
              maxY: chartMaxY,
              short: !isHumidity,
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFECEAE5), width: 1.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _SummaryCell(
                    label: 'MIN',
                    value: isHumidity
                        ? '${minValue.round()}$unitSuffix'
                        : '${minValue.toStringAsFixed(1)}$unitSuffix',
                  ),
                  _SummaryCell(
                    label: 'AVG',
                    value: isHumidity
                        ? '${avgValue.round()}$unitSuffix'
                        : '${avgValue.toStringAsFixed(1)}$unitSuffix',
                  ),
                  _SummaryCell(
                    label: 'MAX',
                    value: isHumidity
                        ? '${maxValue.round()}$unitSuffix'
                        : '${maxValue.toStringAsFixed(1)}$unitSuffix',
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () =>
                  Navigator.pushReplacementNamed(context, AppRoutes.alerts),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  border: Border.all(
                    color: const Color(0xFFFCA5A5),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.circle, size: 10, color: Color(0xFFEF4444)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'HIGH RISK - 2h ago',
                            style: TextStyle(
                              color: Color(0xFFB91C1C),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'Humidity 83%, CO2 1540 ppm',
                            style: TextStyle(
                              color: Color(0xFF8A8880),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeBottomNav(
        currentRoute: AppRoutes.history,
        alertCount: data.alerts.where((a) => a.unread).length,
      ),
    );
  }
}

class _MetricTab extends StatelessWidget {
  const _MetricTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? const Color(0xFF3B82F6) : Colors.transparent,
                width: 2.5,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF3B82F6)
                  : const Color(0xFFC8C6BE),
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.nowLabel,
    required this.lineColor,
    required this.fillColor,
    required this.points,
    required this.minY,
    required this.maxY,
    this.short = false,
  });

  final String title;
  final String nowLabel;
  final Color lineColor;
  final Color fillColor;
  final List<double> points;
  final double minY;
  final double maxY;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final height = short ? 72.0 : 96.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEAE5), width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF8A8880),
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                nowLabel,
                style: TextStyle(
                  color: lineColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: height,
            child: CustomPaint(
              painter: _LineChartPainter(
                points: points,
                minY: minY,
                maxY: maxY,
                lineColor: lineColor,
                fillColor: fillColor,
              ),
              child: Container(),
            ),
          ),
          const SizedBox(height: 4),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '12AM',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFC8C6BE),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '6AM',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFC8C6BE),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '12PM',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFC8C6BE),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '6PM',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFC8C6BE),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Now',
                style: TextStyle(
                  fontSize: 10,
                  color: Color(0xFFC8C6BE),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  _LineChartPainter({
    required this.points,
    required this.minY,
    required this.maxY,
    required this.lineColor,
    required this.fillColor,
  });

  final List<double> points;
  final double minY;
  final double maxY;
  final Color lineColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    final gridPaint = Paint()
      ..color = const Color(0xFFF0EEE9)
      ..strokeWidth = 1;
    canvas.drawLine(Offset.zero, Offset(size.width, 0), gridPaint);
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      gridPaint,
    );
    canvas.drawLine(
      Offset(0, size.height),
      Offset(size.width, size.height),
      gridPaint,
    );

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = i * (size.width / (points.length - 1));
      final normalized = (points[i] - minY) / (maxY - minY);
      final y = size.height - (normalized * size.height).clamp(0, size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fill = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = fillColor.withValues(alpha: .75));
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );

    final dot = path.getBounds().topRight;
    canvas.drawCircle(dot, 4.5, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) =>
      points != oldDelegate.points;
}

class _SummaryCell extends StatelessWidget {
  const _SummaryCell({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: const BoxDecoration(
          border: Border(right: BorderSide(color: Color(0xFFECEAE5), width: 1)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFFB8B6AE),
                fontWeight: FontWeight.w700,
                fontSize: 10,
                letterSpacing: .5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                color: highlight
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF1A1917),
                fontWeight: FontWeight.w700,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
