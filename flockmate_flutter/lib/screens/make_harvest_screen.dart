import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/cycle_form_widgets.dart';

class MakeHarvestScreen extends StatefulWidget {
  final Cycle cycle;
  const MakeHarvestScreen({super.key, required this.cycle});

  @override
  State<MakeHarvestScreen> createState() => _MakeHarvestScreenState();
}

class _MakeHarvestScreenState extends State<MakeHarvestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _growerCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _avgWeightCtrl = TextEditingController();
  final _remarksCtrl = TextEditingController();

  DateTime _harvestDate = DateTime.now();
  bool _isFinal = false;
  bool _loading = false;

  @override
  void dispose() {
    _growerCtrl.dispose();
    _quantityCtrl.dispose();
    _avgWeightCtrl.dispose();
    _remarksCtrl.dispose();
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
        content: Text('Harvest record saved successfully!'),
        backgroundColor: AppTheme.success,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CycleFormScaffold(
      title: 'Make Harvest',
      cycleName: widget.cycle.name,
      accentColor: AppTheme.success,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CycleFormCard(
              sectionTitle: 'Harvest Details',
              children: [
                CycleFormField(
                  label: 'Grower',
                  hint: 'Select or enter grower name',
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
                  hint: 'Enter number of birds harvested',
                  controller: _quantityCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Average Weight (kg)',
                  hint: 'Enter average bird weight',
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
                CycleSwitchRow(
                  label: 'Final Harvest',
                  subtitle: 'Mark if all birds have been collected',
                  value: _isFinal,
                  onChanged: (v) => setState(() => _isFinal = v),
                ),
                const SizedBox(height: 8),
                CycleSubmitButton(
                  label: 'Submit Harvest Report',
                  icon: Icons.scale_outlined,
                  color: AppTheme.success,
                  loading: _loading,
                  onTap: _submit,
                ),
              ],
            ),
            CycleInfoBanner(
              color: AppTheme.success,
              title: 'Harvest Guidelines',
              message:
                  'Record accurate harvest data for each grower. Mark as final harvest when '
                  'all birds have been collected. This information is crucial for performance '
                  'analysis and payment calculations.',
            ),
          ],
        ),
      ),
    );
  }
}
