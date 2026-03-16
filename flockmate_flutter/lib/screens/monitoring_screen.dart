import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/page_header.dart';
import 'dart:math' as math;

class MonitoringScreen extends StatefulWidget {
  const MonitoringScreen({super.key});
  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  double _temperature = 24.5;
  int _humidity = 65;
  String _condition = 'Partly Cloudy';
  String _location = 'Getting location...';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _generateWeather();
  }

  void _generateWeather() {
    final now = DateTime.now();
    final rand = math.Random(now.day + now.month);
    setState(() {
      _temperature = 22 + rand.nextDouble() * 8;
      _humidity = 55 + rand.nextInt(30);
      final conditions = ['Sunny', 'Partly Cloudy', 'Cloudy', 'Light Rain'];
      _condition = conditions[rand.nextInt(conditions.length)];
      _location = 'Local Station';
      _loading = false;
    });
  }

  IconData _getWeatherIcon() {
    switch (_condition) {
      case 'Sunny': return Icons.wb_sunny_rounded;
      case 'Light Rain': return Icons.grain_rounded;
      case 'Cloudy': return Icons.cloud_rounded;
      default: return Icons.cloud_queue_rounded;
    }
  }

  Color _getWeatherColor() {
    switch (_condition) {
      case 'Sunny': return const Color(0xFFF59E0B);
      case 'Light Rain': return AppTheme.info;
      default: return AppTheme.gray;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Environment Monitoring',
              subtitle: 'Real-time flock conditions',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                child: Column(
                  children: [
                    _buildWeatherCard(),
                    const SizedBox(height: 16),
                    _buildIndoorCard(),
                    const SizedBox(height: 16),
                    _buildMetricsGrid(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeatherCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: AppTheme.primary,
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.white))
            : Column(
                children: [
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Outdoor Weather',
                              style: TextStyle(
                                  fontFamily: AppTheme.fontName,
                                  fontSize: 13,
                                  color: Colors.white70)),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.location_on,
                                  color: Colors.white70, size: 14),
                              const SizedBox(width: 4),
                              Text(_location,
                                  style: const TextStyle(
                                      fontFamily: AppTheme.fontName,
                                      fontSize: 12,
                                      color: Colors.white70)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text('${_temperature.toStringAsFixed(1)}°C',
                              style: const TextStyle(
                                  fontFamily: AppTheme.fontName,
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.white)),
                          Text(_condition,
                              style: const TextStyle(
                                  fontFamily: AppTheme.fontName,
                                  fontSize: 16,
                                  color: Colors.white70)),
                        ],
                      ),
                      const Spacer(),
                      Icon(_getWeatherIcon(),
                          size: 72, color: _getWeatherColor()),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 1,
                    color: AppTheme.white.withOpacity(0.2),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _WeatherMetric(
                          icon: Icons.water_drop_outlined,
                          label: 'Humidity',
                          value: '$_humidity%'),
                      _WeatherMetric(
                          icon: Icons.air_rounded,
                          label: 'Wind',
                          value: '12 km/h'),
                      _WeatherMetric(
                          icon: Icons.compress_rounded,
                          label: 'Pressure',
                          value: '1013 hPa'),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildIndoorCard() {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: cardColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Indoor Conditions',
                style: TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: textColor)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _IndoorMetric(
                        label: 'Temperature',
                        value: '${_temperature.toStringAsFixed(1)}°C',
                        icon: Icons.thermostat_rounded,
                        color: AppTheme.warning)),
                const SizedBox(width: 12),
                Expanded(
                    child: _IndoorMetric(
                        label: 'Humidity',
                        value: '$_humidity%',
                        icon: Icons.water_drop_rounded,
                        color: AppTheme.info)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricsGrid() {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final metrics = [
      _MetricData('Air Quality', 'Good', Icons.air_rounded, AppTheme.success, '95 AQI'),
      _MetricData('Ventilation', 'Optimal', Icons.hvac_rounded, AppTheme.primary, ''),
      _MetricData('Light Level', 'Normal', Icons.light_mode_rounded, AppTheme.highlight, '420 lux'),
      _MetricData('NH3 Level', 'Low', Icons.science_rounded, AppTheme.success, '8 ppm'),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: metrics.map((m) => Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        color: cardColor,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: m.color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(m.icon, color: m.color, size: 18),
              ),
              const Spacer(),
              Text(m.label, style: const TextStyle(fontFamily: AppTheme.fontName, fontSize: 12, color: AppTheme.gray)),
              Text(m.status, style: TextStyle(fontFamily: AppTheme.fontName, fontWeight: FontWeight.bold, fontSize: 14, color: m.color)),
            ],
          ),
        ),
      )).toList(),
    );
  }
}

class _WeatherMetric extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _WeatherMetric({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Column(children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontFamily: AppTheme.fontName, color: AppTheme.white, fontWeight: FontWeight.w600, fontSize: 14)),
        Text(label, style: const TextStyle(fontFamily: AppTheme.fontName, color: Colors.white60, fontSize: 11)),
      ]);
}

class _IndoorMetric extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _IndoorMetric({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark
        ? color.withValues(alpha: 0.15)
        : color.withValues(alpha: 0.08);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: TextStyle(fontFamily: AppTheme.fontName, fontWeight: FontWeight.bold, fontSize: 18, color: color)),
          Text(label, style: const TextStyle(fontFamily: AppTheme.fontName, fontSize: 11, color: AppTheme.gray)),
        ]),
      ]),
    );
  }
}

class _MetricData {
  final String label, status, extra;
  final IconData icon;
  final Color color;
  const _MetricData(this.label, this.status, this.icon, this.color, this.extra);
}
