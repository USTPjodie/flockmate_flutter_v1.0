import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/cycle_form_widgets.dart';

class PostHarvestScreen extends StatefulWidget {
  final Cycle cycle;
  const PostHarvestScreen({super.key, required this.cycle});

  @override
  State<PostHarvestScreen> createState() => _PostHarvestScreenState();
}

class _PostHarvestScreenState extends State<PostHarvestScreen> {
  bool _cleaning = false;
  bool _disinfection = false;
  bool _equipmentStorage = false;
  bool _documentation = false;
  bool _facilityInspection = false;
  bool _cycleComplete = false;
  bool _loading = false;

  bool get _allChecked =>
      _cleaning &&
      _disinfection &&
      _equipmentStorage &&
      _documentation &&
      _facilityInspection;

  Future<void> _completeCycle() async {
    if (!_allChecked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please complete all checklist items before marking the cycle as complete.'),
          backgroundColor: AppTheme.warning,
        ),
      );
      return;
    }
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() {
      _loading = false;
      _cycleComplete = true;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Post-harvest checklist completed and cycle marked as complete!'),
        backgroundColor: AppTheme.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CycleFormScaffold(
      title: 'Post-harvest',
      cycleName: widget.cycle.name,
      accentColor: AppTheme.success,
      child: Column(
        children: [
          // Checklist card
          CycleFormCard(
            sectionTitle: 'Post-harvest Checklist',
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Complete all required tasks before marking the cycle as complete',
                  style: TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontSize: 13,
                    color: AppTheme.gray,
                    height: 1.4,
                  ),
                ),
              ),
              CycleChecklistItem(
                title: 'Cleaning',
                description:
                    'Thoroughly clean all facilities and equipment',
                value: _cleaning,
                onTap: () => setState(() => _cleaning = !_cleaning),
              ),
              CycleChecklistItem(
                title: 'Disinfection',
                description:
                    'Apply appropriate disinfectants to all surfaces',
                value: _disinfection,
                onTap: () =>
                    setState(() => _disinfection = !_disinfection),
              ),
              CycleChecklistItem(
                title: 'Equipment Storage',
                description: 'Properly store all equipment for next use',
                value: _equipmentStorage,
                onTap: () => setState(
                    () => _equipmentStorage = !_equipmentStorage),
              ),
              CycleChecklistItem(
                title: 'Documentation',
                description:
                    'Complete and file all required documentation',
                value: _documentation,
                onTap: () =>
                    setState(() => _documentation = !_documentation),
              ),
              CycleChecklistItem(
                title: 'Facility Inspection',
                description:
                    'Conduct final inspection of all facilities',
                value: _facilityInspection,
                onTap: () => setState(
                    () => _facilityInspection = !_facilityInspection),
              ),
            ],
          ),

          // Complete cycle button
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _cycleComplete
                      ? const Color(0xFF166534)
                      : AppTheme.success,
                  foregroundColor: AppTheme.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _cycleComplete || _loading ? null : _completeCycle,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: AppTheme.white),
                      )
                    : Icon(
                        _cycleComplete
                            ? Icons.check_circle_rounded
                            : Icons.lock_rounded,
                        size: 18,
                      ),
                label: Text(
                  _loading
                      ? 'Completing...'
                      : _cycleComplete
                          ? 'Cycle Completed'
                          : 'Mark Cycle as Complete',
                  style: const TextStyle(
                    fontFamily: AppTheme.fontName,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ),

          // Info banner
          CycleInfoBanner(
            color: AppTheme.success,
            title: 'Post-harvest Guidelines',
            message:
                'Completing the post-harvest checklist ensures proper facility preparation '
                'for the next cycle. All growers\' data will be locked once the cycle is marked '
                'as complete. Verify all tasks before finalizing.',
          ),
        ],
      ),
    );
  }
}
