import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/cycle_form_widgets.dart';

class ResubmitHarvestScreen extends StatefulWidget {
  final Cycle cycle;
  const ResubmitHarvestScreen({super.key, required this.cycle});

  @override
  State<ResubmitHarvestScreen> createState() => _ResubmitHarvestScreenState();
}

class _ResubmitHarvestScreenState extends State<ResubmitHarvestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _growerCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _avgWeightCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  DateTime _harvestDate = DateTime.now();
  bool _loading = false;

  @override
  void dispose() {
    _growerCtrl.dispose();
    _quantityCtrl.dispose();
    _avgWeightCtrl.dispose();
    _remarksCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _harvestDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _harvestDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _loading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Harvest record resubmitted successfully!'),
        backgroundColor: AppTheme.warning,
      ),
    );
    Navigator.pop(context);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Harvest Record'),
        content: const Text(
          'Are you sure you want to delete this harvest record? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Harvest record deleted successfully!'),
                  backgroundColor: AppTheme.error,
                ),
              );
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CycleFormScaffold(
      title: 'Resubmit Harvest',
      cycleName: widget.cycle.name,
      accentColor: AppTheme.warning,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CycleInfoBanner(
              color: AppTheme.warning,
              title: 'Resubmission Guidelines',
              message:
                  'Only resubmit harvest records that were previously rejected or contain errors. '
                  'Provide a clear explanation for the changes made to the original submission. '
                  'Use the delete option only for completely incorrect entries.',
            ),
            CycleFormCard(
              sectionTitle: 'Edit Harvest Details',
              children: [
                CycleFormField(
                  label: 'Grower',
                  hint: 'Enter grower name',
                  controller: _growerCtrl,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleDateField(
                  label: 'Harvest Date',
                  date: _harvestDate,
                  onTap: _pickDate,
                ),
                CycleFormField(
                  label: 'Quantity (birds)',
                  hint: 'Enter corrected number of birds',
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Average Weight (kg)',
                  hint: 'Enter corrected average weight',
                  controller: _avgWeightCtrl,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Remarks',
                  hint: 'Enter any additional remarks',
                  controller: _remarksCtrl,
                  maxLines: 3,
                ),
                CycleFormField(
                  label: 'Reason for Resubmission',
                  hint: 'Explain why this record is being resubmitted',
                  controller: _reasonCtrl,
                  maxLines: 3,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleSubmitButton(
                  label: 'Resubmit Harvest Record',
                  icon: Icons.edit_outlined,
                  color: AppTheme.warning,
                  loading: _loading,
                  onTap: _submit,
                ),
              ],
            ),

            // Delete button
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.error,
                    side: const BorderSide(color: AppTheme.error),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _confirmDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text(
                    'Delete Harvest Record',
                    style: TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
