import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/page_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic> _stats = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStats());
  }

  Future<void> _loadStats() async {
    final auth = context.read<AuthProvider>();
    final stats = await SupabaseService.getDashboardStats(
        auth.growerId, auth.role ?? 'grower');
    if (mounted) setState(() { _stats = stats; _loading = false; });
  }

  String _getGreeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Dashboard',
              subtitle: '${_getGreeting()}, ${auth.displayName.split(' ')[0]}',
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: _loadStats,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      // Stats Cards
                      _buildStatsRow(auth),
                      const SizedBox(height: 20),
                      // Performance Chart
                      _buildPerformanceChart(),
                      const SizedBox(height: 20),
                      // AI Insights
                      _buildAiInsights(),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsRow(AuthProvider auth) {
    final isGrower = auth.role == 'grower';
    final cards = isGrower
        ? [
            _StatData('Cycles', _stats['totalCycles']?.toString() ?? '--',
                Icons.sync_alt_rounded, AppTheme.primary),
            _StatData('Birds', _stats['totalBirds']?.toString() ?? '--',
                Icons.egg_alt_rounded, AppTheme.info, useChickenIcon: true),
            _StatData('Survival',
                '${(_stats['survivalRate'] as double? ?? 0).toStringAsFixed(1)}%',
                Icons.trending_up_rounded, AppTheme.success),
          ]
        : [
            _StatData('Active', _stats['activeCycles']?.toString() ?? '--',
                Icons.sync_alt_rounded, AppTheme.primary),
            _StatData('Growers', _stats['growersCount']?.toString() ?? '--',
                Icons.people_rounded, AppTheme.accent),
            _StatData('Birds', _stats['totalBirds']?.toString() ?? '--',
                Icons.egg_alt_rounded, AppTheme.info, useChickenIcon: true),
            _StatData('Survival',
                '${(_stats['survivalRate'] as double? ?? 0).toStringAsFixed(1)}%',
                Icons.trending_up_rounded, AppTheme.success),
          ];

    if (isGrower) {
      return Row(
        children: cards
            .map((c) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: _StatCard(data: c, loading: _loading),
                  ),
                ))
            .toList(),
      );
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 1.6,
      children: cards.map((c) => _StatCard(data: c, loading: _loading)).toList(),
    );
  }

  Widget _buildPerformanceChart() {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: cardColor,
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Performance Trend',
                style: TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textColor)),
            const SizedBox(height: 4),
            const Text('Last 6 cycles',
                style: TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontSize: 12,
                    color: AppTheme.gray)),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 100,
                  barGroups: List.generate(6, (i) {
                    final vals = [78.0, 82.0, 75.0, 88.0, 91.0, 85.0];
                    return BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: vals[i],
                        color: AppTheme.primary,
                        width: 16,
                        borderRadius: BorderRadius.circular(6),
                      )
                    ]);
                  }),
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (v) =>
                        const FlLine(color: Color(0xFFEEEEEE), strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        getTitlesWidget: (v, m) => Text('${v.toInt()}%',
                            style: const TextStyle(
                                fontSize: 10, color: AppTheme.gray)),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, m) => Text(
                            'C${v.toInt() + 1}',
                            style: const TextStyle(
                                fontSize: 10, color: AppTheme.gray)),
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiInsights() {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    final insights = [
      _Insight('Optimal harvest window in 3 days', Icons.auto_awesome_rounded,
          AppTheme.highlight),
      _Insight('Monitor water consumption – 12% drop detected',
          Icons.water_drop_outlined, AppTheme.info),
      _Insight('Feed efficiency above target this cycle',
          Icons.check_circle_outline, AppTheme.success),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          const Icon(Icons.auto_awesome_rounded,
              color: AppTheme.highlight, size: 18),
          const SizedBox(width: 8),
          Text('AI Insights',
              style: TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: textColor)),
        ]),
        const SizedBox(height: 10),
        ...insights.map((i) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              color: cardColor,
              elevation: 1,
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: i.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(i.icon, color: i.color, size: 20),
                ),
                title: Text(i.text,
                    style: TextStyle(
                        fontFamily: AppTheme.fontName,
                        fontSize: 13,
                        color: textColor)),
              ),
            )),
      ],
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool useChickenIcon;
  const _StatData(this.label, this.value, this.icon, this.color,
      {this.useChickenIcon = false});
}

class _Insight {
  final String text;
  final IconData icon;
  final Color color;
  const _Insight(this.text, this.icon, this.color);
}

class _StatCard extends StatelessWidget {
  final _StatData data;
  final bool loading;
  const _StatCard({required this.data, required this.loading});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardBase = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    final shimmerColor = isDark ? AppTheme.darkSurface : AppTheme.lightGray;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.alphaBlend(data.color.withValues(alpha: isDark ? 0.30 : 0.18), cardBase),
              Color.alphaBlend(data.color.withValues(alpha: isDark ? 0.08 : 0.04), cardBase),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: data.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: data.useChickenIcon
                  ? Image.asset('assets/icons/chicken.png',
                      width: 16, height: 16, color: data.color)
                  : Icon(data.icon, color: data.color, size: 16),
            ),
            const SizedBox(height: 6),
            loading
                ? Container(
                    height: 18,
                    width: 36,
                    decoration: BoxDecoration(
                        color: shimmerColor,
                        borderRadius: BorderRadius.circular(4)))
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(data.value,
                        style: TextStyle(
                            fontFamily: AppTheme.fontName,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor)),
                  ),
            const SizedBox(height: 2),
            Text(data.label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontSize: 11,
                    color: AppTheme.gray)),
          ],
        ),
      ),
    );
  }
}
