import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/cycle_form_widgets.dart';

class ResubmitSupplyScreen extends StatefulWidget {
  final Cycle cycle;
  const ResubmitSupplyScreen({super.key, required this.cycle});

  @override
  State<ResubmitSupplyScreen> createState() => _ResubmitSupplyScreenState();
}

class _ResubmitSupplyScreenState extends State<ResubmitSupplyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supplyNameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  DateTime _deliveryDate = DateTime.now();
  bool _loading = false;

  @override
  void dispose() {
    _supplyNameCtrl.dispose();
    _quantityCtrl.dispose();
    _unitCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _loading = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Supply delivery record resubmitted successfully!'),
        backgroundColor: AppTheme.warning,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CycleFormScaffold(
      title: 'Resubmit Supply Delivery',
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
                  'Only resubmit records that were previously rejected or contain errors. '
                  'Provide a clear explanation for the changes made to the original submission.',
            ),
            CycleFormCard(
              sectionTitle: 'Edit Delivery Details',
              children: [
                CycleFormField(
                  label: 'Supply Name',
                  hint: 'Enter supply name',
                  controller: _supplyNameCtrl,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
                CycleTwoColumnRow(
                  left: CycleFormField(
                    label: 'Quantity',
                    hint: 'Enter quantity',
                    controller: _quantityCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                  ),
                  right: CycleFormField(
                    label: 'Unit',
                    hint: 'e.g., kg, bags',
                    controller: _unitCtrl,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Required' : null,
                  ),
                ),
                CycleDateField(
                  label: 'Delivery Date',
                  date: _deliveryDate,
                  onTap: _pickDate,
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
                  label: 'Resubmit Delivery Record',
                  icon: Icons.edit_outlined,
                  color: AppTheme.warning,
                  loading: _loading,
                  onTap: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
