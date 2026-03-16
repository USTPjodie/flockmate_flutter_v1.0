import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/cycle_form_widgets.dart';

class DocLoadingScreen extends StatefulWidget {
  final Cycle cycle;
  const DocLoadingScreen({super.key, required this.cycle});

  @override
  State<DocLoadingScreen> createState() => _DocLoadingScreenState();
}

class _DocLoadingScreenState extends State<DocLoadingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _breedCtrl = TextEditingController();
  final _groupCtrl = TextEditingController();
  final _totalChicksCtrl = TextEditingController();
  final _rejectedCtrl = TextEditingController();
  final _rejectionReasonCtrl = TextEditingController();
  final _sampleWeightCtrl = TextEditingController();
  DateTime _deliveryDate = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _breedCtrl.dispose();
    _groupCtrl.dispose();
    _totalChicksCtrl.dispose();
    _rejectedCtrl.dispose();
    _rejectionReasonCtrl.dispose();
    _sampleWeightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppTheme.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => _saving = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('DOC Loading record saved successfully!'),
        backgroundColor: AppTheme.success,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final rejected = int.tryParse(_rejectedCtrl.text) ?? 0;

    return CycleFormScaffold(
      title: 'DOC Loading',
      cycleName: widget.cycle.name,
      accentColor: AppTheme.info,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CycleFormCard(
              sectionTitle: 'Delivery Details',
              children: [
                CycleFormField(label: 'Breed', controller: _breedCtrl, hint: 'e.g. Ross 308'),
                CycleFormField(label: 'Group', controller: _groupCtrl, hint: 'e.g. Group A'),
                CycleDateField(label: 'Delivery Date', date: _deliveryDate, onTap: _pickDate),
                CycleFormField(
                  label: 'Total Chicks Received',
                  controller: _totalChicksCtrl,
                  hint: 'Enter total count',
                  keyboardType: TextInputType.number,
                  validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
                ),
                CycleFormField(
                  label: 'Rejected Chicks',
                  controller: _rejectedCtrl,
                  hint: 'Enter rejected count',
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
                if (rejected > 0)
                  CycleFormField(
                    label: 'Rejection Reason',
                    controller: _rejectionReasonCtrl,
                    hint: 'Explain the reason for rejection',
                    maxLines: 3,
                  ),
                CycleFormField(
                  label: 'Sample Weight (grams)',
                  controller: _sampleWeightCtrl,
                  hint: 'Enter sample weight',
                  keyboardType: TextInputType.number,
                ),
                CycleSubmitButton(
                  label: 'Submit Loading Record',
                  icon: Icons.egg_alt_outlined,
                  color: AppTheme.info,
                  loading: _saving,
                  onTap: _submit,
                ),
              ],
            ),
            CycleInfoBanner(
              color: AppTheme.info,
              title: 'Instructions',
              message:
                  'Record all DOC delivery details accurately. Rejected chicks should be '
                  'documented with reasons. Sample weights help track chick quality.',
            ),
          ],
        ),
      ),
    );
  }
}
