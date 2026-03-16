import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'doc_loading_screen.dart';
import 'supply_delivery_screen.dart';
import 'resubmit_supply_screen.dart';
import 'make_harvest_screen.dart';
import 'resubmit_harvest_screen.dart';
import 'reconciliation_screen.dart';
import 'post_harvest_screen.dart';

class CycleDetailScreen extends StatelessWidget {
  final Cycle cycle;
  const CycleDetailScreen({super.key, required this.cycle});

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppTheme.success;
      case 'completed':
        return AppTheme.info;
      default:
        return AppTheme.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isTech = auth.role == 'technician' || auth.role == 'admin';
    final statusColor = _statusColor(cycle.status);
    final mortalityRate = cycle.totalChicks > 0
        ? ((cycle.mortalityCount / cycle.totalChicks) * 100)
        : 0.0;
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;

    return Scaffold(
      backgroundColor: bgColor,
      body: CustomScrollView(
        slivers: [
          // Green SliverAppBar matching template style
          SliverAppBar(
            expandedHeight: 100,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: AppTheme.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              if (isTech)
                IconButton(
                  icon: const Icon(Icons.edit_outlined,
                      color: AppTheme.white),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Edit cycle coming soon')));
                  },
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              titlePadding:
                  const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Text(
                cycle.name,
                style: const TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.white,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.primaryDark, AppTheme.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -20,
                      top: -20,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              AppTheme.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 40,
                      bottom: 20,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              AppTheme.white.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status + location row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cycle.status,
                              style: TextStyle(
                                  fontFamily: AppTheme.fontName,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor),
                            ),
                          ],
                        ),
                      ),
                      if (cycle.farmLocation != null) ...[
                        const SizedBox(width: 10),
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: AppTheme.gray),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            cycle.farmLocation!,
                            style: const TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontSize: 13,
                                color: AppTheme.gray),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Performance metrics cards (4 grid)
                  _sectionTitle('Performance Metrics'),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.8,
                    children: [
                      _MetricCard(
                        icon: Icons.egg_outlined,
                        label: 'Total Chicks',
                        value: cycle.totalChicks
                            .toLocaleString(),
                        color: AppTheme.accent,
                      ),
                      _MetricCard(
                        icon: Icons.pets_rounded,
                        label: 'Current Birds',
                        value: cycle.currentBirds
                            .toLocaleString(),
                        color: AppTheme.info,
                      ),
                      _MetricCard(
                        icon: Icons.trending_up_rounded,
                        label: 'Survival Rate',
                        value:
                            '${cycle.survivalRate.toStringAsFixed(1)}%',
                        color: AppTheme.success,
                      ),
                      _MetricCard(
                        icon: Icons.warning_amber_rounded,
                        label: 'Mortality Rate',
                        value:
                            '${mortalityRate.toStringAsFixed(1)}%',
                        color: AppTheme.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Cycle Information
                  _sectionTitle('Cycle Information'),
                  const SizedBox(height: 10),
                  _InfoCard(
                    rows: [
                      _InfoRow(
                          label: 'Farm',
                          value: cycle.farmName ?? 'N/A'),
                      _InfoRow(
                          label: 'Location',
                          value: cycle.farmLocation ?? 'N/A'),
                      _InfoRow(
                          label: 'Start Date',
                          value: cycle.startDate != null
                              ? cycle.startDate!.substring(0, 10)
                              : 'N/A'),
                      _InfoRow(
                          label: 'End Date',
                          value: cycle.endDate != null
                              ? cycle.endDate!.substring(0, 10)
                              : 'Ongoing'),
                      _InfoRow(
                          label: 'Mortality Count',
                          value:
                              cycle.mortalityCount.toString()),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Actions grid (technician only)
                  if (isTech) ...[
                    _sectionTitle('Actions'),
                    const SizedBox(height: 10),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 2.2,
                      children: [
                        _ActionCard(
                          icon: Icons.egg_alt_outlined,
                          label: 'DOC Loading',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  DocLoadingScreen(cycle: cycle),
                            ),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.local_shipping_outlined,
                          label: 'Supply Delivery',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SupplyDeliveryScreen(cycle: cycle),
                            ),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.replay_outlined,
                          label: 'Resubmit Supply',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ResubmitSupplyScreen(cycle: cycle),
                            ),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.scale_outlined,
                          label: 'Make Harvest',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  MakeHarvestScreen(cycle: cycle),
                            ),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.edit_outlined,
                          label: 'Resubmit Harvest',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ResubmitHarvestScreen(cycle: cycle),
                            ),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.bar_chart_rounded,
                          label: 'Reconciliation',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ReconciliationScreen(cycle: cycle),
                            ),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.checklist_rounded,
                          label: 'Post-harvest',
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  PostHarvestScreen(cycle: cycle),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 100),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) => Text(
        title,
        style: const TextStyle(
          fontFamily: AppTheme.fontName,
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: AppTheme.nearlyBlack,
        ),
      );
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _MetricCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    return Card(
      elevation: 2,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(value,
                      style: TextStyle(
                          fontFamily: AppTheme.fontName,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color)),
                  Text(label,
                      style: const TextStyle(
                          fontFamily: AppTheme.fontName,
                          fontSize: 10,
                          color: AppTheme.gray),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoRow> rows;
  const _InfoCard({required this.rows});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    return Card(
      elevation: 2,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: cardColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: rows
              .map(
                (r) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(r.label,
                          style: const TextStyle(
                              fontFamily: AppTheme.fontName,
                              fontSize: 14,
                              color: AppTheme.gray)),
                      Flexible(
                        child: Text(r.value,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textColor),
                            overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _InfoRow {
  final String label, value;
  const _InfoRow({required this.label, required this.value});
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ActionCard(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    final iconBg = isDark ? AppTheme.primary.withValues(alpha: 0.2) : AppTheme.primaryLight;
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14)),
        color: cardColor,
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppTheme.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textColor),
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppTheme.gray, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}

extension _IntExt on int {
  String toLocaleString() {
    final s = toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
