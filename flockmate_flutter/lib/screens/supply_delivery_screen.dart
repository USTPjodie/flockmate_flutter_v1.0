import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/cycle_form_widgets.dart';

class SupplyDeliveryScreen extends StatefulWidget {
  final Cycle cycle;
  const SupplyDeliveryScreen({super.key, required this.cycle});

  @override
  State<SupplyDeliveryScreen> createState() => _SupplyDeliveryScreenState();
}

class _SupplyDeliveryScreenState extends State<SupplyDeliveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _supplyNameCtrl = TextEditingController();
  final _quantityCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _deliveryDate = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _supplyNameCtrl.dispose();
    _quantityCtrl.dispose();
    _unitCtrl.dispose();
    _notesCtrl.dispose();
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
          colorScheme:
              Theme.of(ctx).colorScheme.copyWith(primary: AppTheme.primary),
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
        content: Text('Supply delivery record saved successfully!'),
        backgroundColor: AppTheme.success,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return CycleFormScaffold(
      title: 'Supply Delivery',
      cycleName: widget.cycle.name,
      accentColor: const Color(0xFF8B5CF6),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CycleFormCard(
              sectionTitle: 'Delivery Details',
              children: [
                CycleFormField(
                  label: 'Supply Name',
                  controller: _supplyNameCtrl,
                  hint: 'e.g. Feed, Medicine, Vitamins',
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Required' : null,
                ),
                CycleTwoColumnRow(
                  left: CycleFormField(
                    label: 'Quantity',
                    controller: _quantityCtrl,
                    hint: 'Enter quantity',
                    keyboardType: TextInputType.number,
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                  right: CycleFormField(
                    label: 'Unit',
                    controller: _unitCtrl,
                    hint: 'e.g. kg, bags',
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Required' : null,
                  ),
                ),
                CycleDateField(
                  label: 'Delivery Date',
                  date: _deliveryDate,
                  onTap: _pickDate,
                ),
                CycleFormField(
                  label: 'Notes',
                  controller: _notesCtrl,
                  hint: 'Enter any additional notes',
                  maxLines: 3,
                ),
                CycleSubmitButton(
                  label: 'Submit Delivery Record',
                  icon: Icons.local_shipping_outlined,
                  color: const Color(0xFF8B5CF6),
                  loading: _saving,
                  onTap: _submit,
                ),
              ],
            ),
            CycleInfoBanner(
              color: const Color(0xFF8B5CF6),
              title: 'Instructions',
              message:
                  'Record all supply deliveries to growers. Include accurate quantities '
                  'and delivery dates. This information helps track resource usage and '
                  'costs throughout the cycle.',
            ),
          ],
        ),
      ),
    );
  }
}
