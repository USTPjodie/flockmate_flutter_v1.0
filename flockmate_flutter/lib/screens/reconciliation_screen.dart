import 'package:flutter/material.dart';
import '../models/models.dart';
import '../widgets/cycle_form_widgets.dart';

class ReconciliationScreen extends StatefulWidget {
  final Cycle cycle;
  const ReconciliationScreen({super.key, required this.cycle});

  @override
  State<ReconciliationScreen> createState() => _ReconciliationScreenState();
}

class _ReconciliationScreenState extends State<ReconciliationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _mortalityCtrl = TextEditingController();
  final _avgLiveWeightCtrl = TextEditingController();
  final _fcrCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  bool _loading = false;

  // Accent color: indigo #6366f1
  static const Color _accent = Color(0xFF6366F1);

  @override
  void dispose() {
    _mortalityCtrl.dispose();
    _avgLiveWeightCtrl.dispose();
    _fcrCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _loading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Performance reconciliation saved successfully!'),
        backgroundColor: _accent,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cycle = widget.cycle;
    return CycleFormScaffold(
      title: 'Reconciliation of Performance',
      cycleName: cycle.name,
      accentColor: _accent,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Performance Indicators form
            CycleFormCard(
              sectionTitle: 'Performance Indicators',
              children: [
                CycleFormField(
                  label: 'Mortality Rate (%)',
                  hint: 'Enter mortality rate',
                  controller: _mortalityCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Average Live Weight (kg)',
                  hint: 'Enter average live weight',
                  controller: _avgLiveWeightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Feed Consumption Ratio',
                  hint: 'Enter feed conversion ratio',
                  controller: _fcrCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Additional Notes',
                  hint: 'Enter any additional observations',
                  controller: _notesCtrl,
                  maxLines: 4,
                ),
                CycleSubmitButton(
                  label: 'Save Reconciled Performance',
                  icon: Icons.description_outlined,
                  color: _accent,
                  loading: _loading,
                  onTap: _submit,
                ),
              ],
            ),

            // Cycle Performance Summary card
            CycleFormCard(
              sectionTitle: 'Cycle Performance Summary',
              children: [
                CycleSummaryRow(
                  label: 'Total Chickens Started',
                  value: cycle.totalChicks.toString(),
                ),
                CycleSummaryRow(
                  label: 'Current Birds',
                  value: cycle.currentBirds.toString(),
                ),
                CycleSummaryRow(
                  label: 'Total Mortality',
                  value: cycle.mortalityCount.toString(),
                ),
                CycleSummaryRow(
                  label: 'Survival Rate',
                  value:
                      '${cycle.survivalRate.toStringAsFixed(1)}%',
                  isLast: true,
                ),
              ],
            ),

            // Info banner
            CycleInfoBanner(
              color: _accent,
              title: 'Reconciliation Guidelines',
              message:
                  'Finalize and record all performance indicators at the end of the cycle. '
                  'These metrics are essential for reporting, analysis, and future planning. '
                  'Ensure all data is accurate and complete before saving.',
            ),
          ],
        ),
      ),
    );
  }
}
