import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/supabase_service.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/page_header.dart';
import 'cycle_detail_screen.dart';
import 'new_cycle_screen.dart';

class CyclesScreen extends StatefulWidget {
  const CyclesScreen({super.key});
  @override
  State<CyclesScreen> createState() => _CyclesScreenState();
}

class _CyclesScreenState extends State<CyclesScreen>
    with SingleTickerProviderStateMixin {
  List<Cycle> _cycles = [];
  bool _loading = true;
  String _filter = 'All';
  late AnimationController _fabAnim;

  final List<String> _tabs = ['All', 'Active', 'Completed', 'New'];

  @override
  void initState() {
    super.initState();
    _fabAnim = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _fabAnim.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _fabAnim.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    try {
      final cycles = auth.role == 'grower' && auth.growerId != null
          ? await SupabaseService.getCyclesByGrowerId(auth.growerId!)
          : await SupabaseService.getAllCycles();
      if (mounted) {
        setState(() {
          _cycles = cycles;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Cycle> get _filtered => _filter == 'All'
      ? _cycles
      : _cycles
          .where((c) => c.status.toLowerCase() == _filter.toLowerCase())
          .toList();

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
    final isTech = auth.role == 'technician';
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightGray;
    final tabInactiveColor = isDark ? AppTheme.darkSurface : AppTheme.white;
    final tabTextColor = isDark ? AppTheme.darkSubtext : AppTheme.darkGray;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: 'Poultry Cycles',
              subtitle: '${_cycles.length} total cycles',
            ),
            // Filter tabs
            Container(
              height: 44,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _tabs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final t = _tabs[i];
                  final active = _filter == t;
                  return GestureDetector(
                    onTap: () => setState(() => _filter = t),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.primary : tabInactiveColor,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: active
                            ? [
                                BoxShadow(
                                  color: AppTheme.primary
                                      .withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                )
                              ]
                            : [],
                      ),
                      child: Text(
                        t,
                        style: TextStyle(
                          fontFamily: AppTheme.fontName,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: active
                              ? AppTheme.white
                              : tabTextColor,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: _load,
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: AppTheme.primary))
                    : _filtered.isEmpty
                        ? _buildEmpty()
                        : ListView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(16, 0, 16, 100),
                            itemCount: _filtered.length,
                            itemBuilder: (_, i) => _CycleCard(
                              cycle: _filtered[i],
                              statusColor:
                                  _statusColor(_filtered[i].status),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CycleDetailScreen(
                                      cycle: _filtered[i]),
                                ),
                              ).then((_) => _load()),
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: isTech
          ? ScaleTransition(
              scale: CurvedAnimation(
                  parent: _fabAnim, curve: Curves.elasticOut),
              child: FloatingActionButton.extended(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NewCycleScreen()),
                ).then((_) => _load()),
                backgroundColor: AppTheme.primary,
                icon: const Icon(Icons.add_rounded, color: AppTheme.white),
                label: const Text(
                  'New Cycle',
                  style: TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.white),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildEmpty() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sync_alt_rounded,
                size: 64, color: AppTheme.gray.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(
              _filter == 'All'
                  ? 'No cycles found'
                  : 'No $_filter cycles',
              style: AppTheme.subtitle.copyWith(color: AppTheme.gray),
            ),
            const SizedBox(height: 8),
            Text(
              'Pull down to refresh',
              style: AppTheme.caption,
            ),
          ],
        ),
      );
}

class _CycleCard extends StatelessWidget {
  final Cycle cycle;
  final Color statusColor;
  final VoidCallback onTap;
  const _CycleCard(
      {required this.cycle,
      required this.statusColor,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final mortalityRate = cycle.totalChicks > 0
        ? ((cycle.mortalityCount / cycle.totalChicks) * 100)
        : 0.0;
    final isDark = Theme.of(context).colorScheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppTheme.darkCard : AppTheme.white;
    final textColor = isDark ? AppTheme.darkText : AppTheme.nearlyBlack;
    final dividerColor = isDark ? AppTheme.darkBorder : AppTheme.lightGray;

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: cardColor,
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cycle.name,
                          style: TextStyle(
                              fontFamily: AppTheme.fontName,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: textColor),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (cycle.farmLocation != null) ...[
                          const SizedBox(height: 3),
                          Row(children: [
                            const Icon(Icons.location_on_outlined,
                                size: 12, color: AppTheme.gray),
                            const SizedBox(width: 3),
                            Text(cycle.farmLocation!,
                                style: const TextStyle(
                                    fontFamily: AppTheme.fontName,
                                    fontSize: 11,
                                    color: AppTheme.gray)),
                          ]),
                        ],
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(cycle.status,
                            style: TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: statusColor)),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.chevron_right_rounded,
                          color: AppTheme.gray, size: 18),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Divider
              Container(height: 1, color: dividerColor),
              const SizedBox(height: 12),
              // Stats row
              Row(
                children: [
                  _StatItem(
                      icon: Icons.egg_outlined,
                      label: 'Chicks',
                      value: cycle.totalChicks.toString(),
                      color: AppTheme.accent),
                  _StatItem(
                      icon: Icons.pets_rounded,
                      label: 'Birds',
                      value: cycle.currentBirds.toString(),
                      color: AppTheme.info,
                      useChickenIcon: true),
                  _StatItem(
                      icon: Icons.trending_up_rounded,
                      label: 'Survival',
                      value:
                          '${cycle.survivalRate.toStringAsFixed(1)}%',
                      color: AppTheme.success),
                  _StatItem(
                      icon: Icons.warning_amber_rounded,
                      label: 'Mortality',
                      value: '${mortalityRate.toStringAsFixed(1)}%',
                      color: AppTheme.error),
                ],
              ),
              if (cycle.startDate != null) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 12, color: AppTheme.gray),
                        const SizedBox(width: 4),
                        Text(
                          'Started: ${cycle.startDate!.substring(0, 10)}',
                          style: const TextStyle(
                              fontFamily: AppTheme.fontName,
                              fontSize: 11,
                              color: AppTheme.gray),
                        ),
                      ],
                    ),
                    if (cycle.endDate != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.flag_outlined,
                              size: 12, color: AppTheme.gray),
                          const SizedBox(width: 4),
                          Text(
                            'End: ${cycle.endDate!.substring(0, 10)}',
                            style: const TextStyle(
                                fontFamily: AppTheme.fontName,
                                fontSize: 11,
                                color: AppTheme.gray),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  final bool useChickenIcon;
  const _StatItem(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color,
      this.useChickenIcon = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          useChickenIcon
              ? Image.asset('assets/icons/chicken.png',
                  width: 16, height: 16, color: color)
              : Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: const TextStyle(
                  fontFamily: AppTheme.fontName,
                  fontSize: 10,
                  color: AppTheme.gray)),
        ],
      ),
    );
  }
}
